import AppKit
import CoreGraphics

/// A desktop window must never become key or main. This prevents Finder clicks
/// and menu-bar interactions from promoting it into an ordinary application
/// window even though it is continuously kept visible.
private final class DesktopVideoWindow: NSWindow {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

/// Owns one click-through AVFoundation window per display, using the exact
/// Finder-icon-minus-one window level and periodic reattachment.
final class WallpaperWindowController: NSObject {
    private struct DisplayEntry {
        let screenNumber: NSNumber
        let window: DesktopVideoWindow
        let videoView: CrossfadeVideoView
    }

    private var entries: [DisplayEntry] = []
    private var reattachTimer: Timer?
    private var videoURLs: [URL] = []
    private var playbackOrder: VideoPlaybackOrder = .sequential
    private var soundEnabled = false

    private(set) var isEnabled = false
    private(set) var isPaused = false

    @discardableResult
    func start(videoURLs: [URL], playbackOrder: VideoPlaybackOrder,
               soundEnabled: Bool) -> Bool {
        if isEnabled {
            updatePlaylist(videoURLs: videoURLs, playbackOrder: playbackOrder)
            setSoundEnabled(soundEnabled)
            return true
        }
        guard !videoURLs.isEmpty else { return false }

        self.videoURLs = videoURLs
        self.playbackOrder = playbackOrder
        self.soundEnabled = soundEnabled
        isEnabled = true
        isPaused = false
        rebuildForCurrentScreens()
        startReattachTimer()
        return true
    }

    func updatePlaylist(videoURLs: [URL], playbackOrder: VideoPlaybackOrder) {
        guard !videoURLs.isEmpty else {
            stop()
            return
        }
        self.videoURLs = videoURLs
        self.playbackOrder = playbackOrder
        if isEnabled {
            rebuildForCurrentScreens()
        }
    }

    /// Changes only how the next clip is chosen. The current AVPlayerItem and
    /// playback time remain untouched.
    func setPlaybackOrder(_ order: VideoPlaybackOrder) {
        playbackOrder = order
        entries.forEach { $0.videoView.setPlaybackOrder(order) }
    }

    func stop() {
        reattachTimer?.invalidate()
        reattachTimer = nil
        entries.forEach {
            $0.videoView.pause()
            $0.window.orderOut(nil)
        }
        entries.removeAll()
        isEnabled = false
        isPaused = false
    }

    func setPaused(_ paused: Bool) {
        guard isEnabled else { return }
        isPaused = paused
        for entry in entries {
            paused ? entry.videoView.pause() : entry.videoView.play()
        }
    }

    func setSoundEnabled(_ enabled: Bool) {
        soundEnabled = enabled
        entries.forEach { $0.videoView.setSoundEnabled(enabled) }
    }

    func rebuildForCurrentScreens() {
        guard isEnabled else { return }
        entries.forEach {
            $0.videoView.pause()
            $0.window.orderOut(nil)
        }
        entries.removeAll()

        for screen in NSScreen.screens {
            let screenNumber = (screen.deviceDescription[
                NSDeviceDescriptionKey("NSScreenNumber")
            ] as? NSNumber) ?? NSNumber(value: entries.count)
            let video = CrossfadeVideoView(
                frame: NSRect(origin: .zero, size: screen.frame.size),
                urls: videoURLs,
                playbackOrder: playbackOrder,
                soundEnabled: soundEnabled
            )
            video.autoresizingMask = [.width, .height]

            let window = DesktopVideoWindow(contentRect: screen.frame,
                                             styleMask: [.borderless],
                                             backing: .buffered,
                                             defer: false,
                                             screen: screen)
            window.contentView = video
            video.layoutSubtreeIfNeeded()
            entries.append(DisplayEntry(screenNumber: screenNumber,
                                        window: window,
                                        videoView: video))
            attach(entry: entries[entries.count - 1], log: true)
            if !isPaused { video.play() }
        }
        NSLog("VideoWallpaper: video desktop enabled on %ld display(s) with %ld clip(s)",
              entries.count, videoURLs.count)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            guard let self = self, self.isEnabled else { return }
            for entry in self.entries {
                let visible = entry.window.occlusionState.contains(.visible)
                NSLog("VideoWallpaper: display %@ window visible=%@ %@",
                      entry.screenNumber, visible ? "yes" : "no",
                      entry.videoView.playbackDiagnostic)
            }
        }
    }

    func reattach() {
        guard isEnabled else { return }
        if NSApp.isHidden {
            NSApp.unhideWithoutActivation()
        }
        entries.forEach { attach(entry: $0, log: false) }
    }

    private func startReattachTimer() {
        reattachTimer?.invalidate()
        let timer = Timer(timeInterval: 0.40, repeats: true) { [weak self] _ in
            self?.reattach()
        }
        RunLoop.main.add(timer, forMode: .common)
        reattachTimer = timer
    }

    private func attach(entry: DisplayEntry, log: Bool) {
        let window = entry.window
        let desktopLevel = CGWindowLevelForKey(.desktopIconWindow) - 1
        window.level = NSWindow.Level(rawValue: Int(desktopLevel))
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle,
                                     .fullScreenAuxiliary]
        window.isOpaque = true
        window.backgroundColor = .black
        window.ignoresMouseEvents = true
        window.hasShadow = false
        window.hidesOnDeactivate = false
        window.canHide = false
        window.isExcludedFromWindowsMenu = true
        window.isReleasedWhenClosed = false
        window.alphaValue = 1.0
        window.orderFrontRegardless()
        if log {
            NSLog("VideoWallpaper: attached display %@ window %ld below Finder icons at level %ld",
                  entry.screenNumber, window.windowNumber, window.level.rawValue)
        }
    }
}
