import AppKit
import AVFoundation
import QuartzCore

/// Discovers bundled ocean footage. Keeping the `video` directory as an Xcode
/// folder reference means newly added MP4/MOV/M4V files automatically become
/// part of the application on the next build.
enum OceanVideoLibrary {
    private static let supportedExtensions = Set(["mp4", "mov", "m4v"])
    private static let defaultFilename = "video-1080.mp4"

    static func videoURLs(in bundle: Bundle) -> [URL] {
        guard let resourceURL = bundle.resourceURL else { return [] }
        let manager = FileManager.default
        let candidates = [
            resourceURL.appendingPathComponent("video", isDirectory: true),
            resourceURL.appendingPathComponent("Videos", isDirectory: true),
            resourceURL
        ]

        var result: [URL] = []
        var seen = Set<String>()
        for directory in candidates where manager.fileExists(atPath: directory.path) {
            guard let enumerator = manager.enumerator(
                at: directory,
                includingPropertiesForKeys: [.isRegularFileKey],
                options: [.skipsHiddenFiles, .skipsPackageDescendants]
            ) else { continue }

            for case let url as URL in enumerator {
                guard supportedExtensions.contains(url.pathExtension.lowercased()),
                      !seen.contains(url.standardizedFileURL.path) else { continue }
                seen.insert(url.standardizedFileURL.path)
                result.append(url)
            }
        }
        return result.sorted {
            if $0.lastPathComponent == defaultFilename { return true }
            if $1.lastPathComponent == defaultFilename { return false }
            return $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending
        }
    }
}

/// Native AVFoundation video surface with two players. The inactive player is
/// started shortly before the active clip ends and the layers crossfade, which
/// hides hard cuts between clips and also softens a single clip looping to its
/// own first frame.
final class CrossfadeVideoView: NSView {
    private let urls: [URL]
    private let fadeDuration: TimeInterval
    private var playbackOrder: VideoPlaybackOrder
    private var soundEnabled: Bool
    private let players = [AVPlayer(), AVPlayer()]
    private let playerLayers: [AVPlayerLayer]
    private var activeSlot = 0
    private var clipIndex = 0
    private var timeObserver: Any?
    private weak var observedPlayer: AVPlayer?
    private var endObserver: NSObjectProtocol?
    private var isTransitioning = false
    private var shouldPlay = false
    private var audioFadeGeneration = 0

    init(frame: NSRect, urls: [URL], playbackOrder: VideoPlaybackOrder,
         soundEnabled: Bool, fadeDuration: TimeInterval = 1.25) {
        self.urls = urls
        self.fadeDuration = fadeDuration
        self.playbackOrder = playbackOrder
        self.soundEnabled = soundEnabled
        playerLayers = players.map(AVPlayerLayer.init(player:))
        super.init(frame: frame)

        wantsLayer = true
        layer = CALayer()
        layer?.backgroundColor = NSColor.black.cgColor
        layer?.masksToBounds = true

        for (index, videoLayer) in playerLayers.enumerated() {
            videoLayer.videoGravity = .resizeAspectFill
            videoLayer.backgroundColor = NSColor.black.cgColor
            videoLayer.opacity = index == 0 ? 1 : 0
            // Desktop-level windows do not always receive an initial AppKit
            // layout pass because they can never become key. Give AVPlayerLayer
            // a real size immediately instead of leaving it at its 0×0 default.
            videoLayer.frame = bounds
            layer?.addSublayer(videoLayer)
        }
        for (index, player) in players.enumerated() {
            player.isMuted = !soundEnabled
            player.volume = index == 0 ? 1.0 : 0.0
            player.actionAtItemEnd = .pause
            player.preventsDisplaySleepDuringVideoPlayback = false
        }

        if let first = urls.first {
            players[0].replaceCurrentItem(with: AVPlayerItem(url: first))
            observeActivePlayer()
        }
    }

    required init?(coder: NSCoder) {
        return nil
    }

    deinit {
        removeObservers()
    }

    override func layout() {
        super.layout()
        resizePlayerLayers()
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        resizePlayerLayers()
    }

    var playbackDiagnostic: String {
        let player = players[activeSlot]
        let status: String
        switch player.timeControlStatus {
        case .playing: status = "playing"
        case .paused: status = "paused"
        case .waitingToPlayAtSpecifiedRate: status = "waiting"
        @unknown default: status = "unknown"
        }
        let size = playerLayers[activeSlot].bounds.size
        return "status=\(status) muted=\(player.isMuted ? "yes" : "no") time=\(String(format: "%.2f", player.currentTime().seconds)) layer=\(Int(size.width))x\(Int(size.height))"
    }

    private func resizePlayerLayers() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        playerLayers.forEach { $0.frame = bounds }
        CATransaction.commit()
    }

    func play() {
        guard !urls.isEmpty else { return }
        shouldPlay = true
        players[activeSlot].play()
    }

    func pause() {
        shouldPlay = false
        players.forEach { $0.pause() }
    }

    func setSoundEnabled(_ enabled: Bool) {
        soundEnabled = enabled
        audioFadeGeneration += 1
        for (index, player) in players.enumerated() {
            player.isMuted = !enabled
            player.volume = index == activeSlot ? 1.0 : 0.0
        }
    }

    func setPlaybackOrder(_ order: VideoPlaybackOrder) {
        playbackOrder = order
    }

    private func observeActivePlayer() {
        removeObservers()
        let player = players[activeSlot]
        observedPlayer = player
        timeObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.20, preferredTimescale: 600),
            queue: .main
        ) { [weak self] currentTime in
            self?.handlePlaybackTime(currentTime)
        }
        if let item = player.currentItem {
            endObserver = NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: item,
                queue: .main
            ) { [weak self] _ in
                self?.transitionToNext(immediate: true)
            }
        }
    }

    private func removeObservers() {
        if let token = timeObserver, let player = observedPlayer {
            player.removeTimeObserver(token)
        }
        timeObserver = nil
        observedPlayer = nil
        if let token = endObserver {
            NotificationCenter.default.removeObserver(token)
        }
        endObserver = nil
    }

    private func handlePlaybackTime(_ currentTime: CMTime) {
        guard !isTransitioning,
              let item = players[activeSlot].currentItem else { return }
        let duration = item.duration.seconds
        let current = currentTime.seconds
        guard duration.isFinite, current.isFinite, duration > 0 else { return }
        let usableFade = min(fadeDuration, max(0.15, duration * 0.20))
        if duration - current <= usableFade {
            transitionToNext(immediate: false)
        }
    }

    private func transitionToNext(immediate: Bool) {
        guard !urls.isEmpty, !isTransitioning else { return }
        isTransitioning = true
        removeObservers()

        let oldSlot = activeSlot
        let nextSlot = 1 - oldSlot
        let nextIndex = nextClipIndex()
        let oldPlayer = players[oldSlot]
        let nextPlayer = players[nextSlot]
        let oldLayer = playerLayers[oldSlot]
        let nextLayer = playerLayers[nextSlot]
        nextPlayer.replaceCurrentItem(with: AVPlayerItem(url: urls[nextIndex]))
        oldPlayer.isMuted = !soundEnabled
        nextPlayer.isMuted = !soundEnabled
        oldPlayer.volume = 1.0
        nextPlayer.volume = soundEnabled ? 0.0 : 1.0

        nextPlayer.seek(to: .zero, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] ready in
            guard let self = self, ready else {
                self?.isTransitioning = false
                return
            }
            if self.shouldPlay { nextPlayer.play() }
            let duration = immediate ? 0.20 : self.fadeDuration
            if self.soundEnabled {
                self.crossfadeAudio(from: oldPlayer, to: nextPlayer, duration: duration)
            }
            CATransaction.begin()
            CATransaction.setAnimationDuration(duration)
            CATransaction.setAnimationTimingFunction(CAMediaTimingFunction(name: .easeInEaseOut))
            oldLayer.opacity = 0
            nextLayer.opacity = 1
            CATransaction.setCompletionBlock { [weak self] in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    oldPlayer.pause()
                    oldPlayer.replaceCurrentItem(with: nil)
                    oldPlayer.volume = 0.0
                    nextPlayer.volume = 1.0
                    self.activeSlot = nextSlot
                    self.clipIndex = nextIndex
                    self.isTransitioning = false
                    self.observeActivePlayer()
                    if self.shouldPlay { nextPlayer.play() }
                }
            }
            CATransaction.commit()
        }
    }

    private func crossfadeAudio(from oldPlayer: AVPlayer, to nextPlayer: AVPlayer,
                                duration: TimeInterval) {
        audioFadeGeneration += 1
        let generation = audioFadeGeneration
        let steps = 20
        for step in 1...steps {
            let progress = Float(step) / Float(steps)
            DispatchQueue.main.asyncAfter(
                deadline: .now() + duration * Double(progress)
            ) { [weak self, weak oldPlayer, weak nextPlayer] in
                guard let self = self,
                      self.audioFadeGeneration == generation,
                      self.soundEnabled,
                      let oldPlayer = oldPlayer,
                      let nextPlayer = nextPlayer else { return }
                oldPlayer.volume = 1.0 - progress
                nextPlayer.volume = progress
            }
        }
    }

    private func nextClipIndex() -> Int {
        guard urls.count > 1 else { return 0 }
        switch playbackOrder {
        case .sequential:
            return (clipIndex + 1) % urls.count
        case .random:
            // Pick uniformly from every clip except the one currently playing,
            // avoiding immediate repeats while still reshuffling every change.
            var candidate = Int.random(in: 0..<(urls.count - 1))
            if candidate >= clipIndex { candidate += 1 }
            return candidate
        case .single:
            return clipIndex
        }
    }
}
