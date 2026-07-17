import Foundation

enum VideoPlaybackOrder: String, CaseIterable {
    case sequential
    case random
    case single

    var displayName: String {
        switch self {
        case .sequential: return L("playback.sequential")
        case .random: return L("playback.random")
        case .single: return L("playback.single")
        }
    }
}

/// Persistent user-managed movie library. The application is not sandboxed,
/// so ordinary file URLs remain readable across launches without security-
/// scoped bookmarks. Missing or moved files are ignored without losing the
/// remaining playlist.
final class VideoPlaylistStore {
    private enum Keys {
        static let externalPaths = "Sharks3DVideoLibraryExternalPaths"
        static let selectedPath = "Sharks3DVideoLibrarySelectedPath"
        static let playbackOrder = "Sharks3DVideoLibraryPlaybackOrder"
        static let soundEnabled = "Sharks3DVideoLibrarySoundEnabled"
        static let excludedBundledVideos = "VideoWallpaperExcludedBundledVideos"
    }

    private static let supportedExtensions = Set(["mp4", "mov", "m4v"])
    private let defaults = UserDefaults.standard
    private let bundle: Bundle
    private(set) var externalPaths: [String]
    private(set) var selectedPath: String?
    private(set) var playbackOrder: VideoPlaybackOrder
    private(set) var soundEnabled: Bool
    private var excludedBundledVideos: Set<String>

    init(bundle: Bundle = .main) {
        let storedDefaults = UserDefaults.standard
        self.bundle = bundle
        externalPaths = storedDefaults.stringArray(forKey: Keys.externalPaths) ?? []
        selectedPath = storedDefaults.string(forKey: Keys.selectedPath)
        playbackOrder = VideoPlaybackOrder(
            rawValue: storedDefaults.string(forKey: Keys.playbackOrder) ?? ""
        ) ?? .sequential
        soundEnabled = storedDefaults.bool(forKey: Keys.soundEnabled)
        excludedBundledVideos = Set(
            storedDefaults.stringArray(forKey: Keys.excludedBundledVideos) ?? []
        )
        externalPaths = Self.uniquePaths(externalPaths)
    }

    var availableVideos: [URL] {
        let bundled = OceanVideoLibrary.videoURLs(in: bundle).filter { url in
            guard let identifier = bundledIdentifier(for: url) else { return true }
            return !excludedBundledVideos.contains(identifier)
        }
        let external = externalPaths.compactMap { path -> URL? in
            guard FileManager.default.fileExists(atPath: path),
                  Self.supportedExtensions.contains(
                    URL(fileURLWithPath: path).pathExtension.lowercased()
                  ) else { return nil }
            return URL(fileURLWithPath: path)
        }
        var seen = Set<String>()
        return (bundled + external).filter {
            seen.insert($0.standardizedFileURL.path).inserted
        }
    }

    var selectedVideoURL: URL? {
        let videos = availableVideos
        if let selectedPath = selectedPath,
           let match = videos.first(where: {
               $0.standardizedFileURL.path == selectedPath
           }) {
            return match
        }
        return videos.first
    }

    var canRemoveSelectedVideo: Bool {
        selectedVideoURL != nil && availableVideos.count > 1
    }

    func playbackURLs() -> [URL] {
        let videos = availableVideos
        guard let selected = selectedVideoURL,
              let index = videos.firstIndex(of: selected) else { return videos }
        return Array(videos[index...]) + Array(videos[..<index])
    }

    func add(_ urls: [URL]) {
        let validPaths = urls.compactMap { url -> String? in
            let normalized = url.standardizedFileURL
            guard Self.supportedExtensions.contains(normalized.pathExtension.lowercased()),
                  FileManager.default.fileExists(atPath: normalized.path) else { return nil }
            return normalized.path
        }
        guard !validPaths.isEmpty else { return }
        externalPaths = Self.uniquePaths(externalPaths + validPaths)
        selectedPath = validPaths[0]
        persist()
    }

    func select(_ url: URL) {
        let path = url.standardizedFileURL.path
        guard availableVideos.contains(where: {
            $0.standardizedFileURL.path == path
        }) else { return }
        selectedPath = path
        persist()
    }

    @discardableResult
    func removeSelectedVideo() -> Bool {
        let videos = availableVideos
        guard videos.count > 1,
              let selectedURL = selectedVideoURL,
              let selectedIndex = videos.firstIndex(of: selectedURL) else {
            return false
        }

        let selected = selectedURL.standardizedFileURL.path
        if externalPaths.contains(selected) {
            externalPaths.removeAll { $0 == selected }
        } else if let identifier = bundledIdentifier(for: selectedURL) {
            excludedBundledVideos.insert(identifier)
        } else {
            return false
        }

        let remaining = availableVideos
        selectedPath = remaining[min(selectedIndex, remaining.count - 1)]
            .standardizedFileURL.path
        persist()
        return true
    }

    func setPlaybackOrder(_ order: VideoPlaybackOrder) {
        playbackOrder = order
        persist()
    }

    func setSoundEnabled(_ enabled: Bool) {
        soundEnabled = enabled
        persist()
    }

    private func persist() {
        defaults.set(externalPaths, forKey: Keys.externalPaths)
        defaults.set(selectedPath, forKey: Keys.selectedPath)
        defaults.set(playbackOrder.rawValue, forKey: Keys.playbackOrder)
        defaults.set(soundEnabled, forKey: Keys.soundEnabled)
        defaults.set(excludedBundledVideos.sorted(), forKey: Keys.excludedBundledVideos)
    }

    private func bundledIdentifier(for url: URL) -> String? {
        guard let resourceURL = bundle.resourceURL else { return nil }
        let resourcePath = resourceURL.standardizedFileURL.path
        let videoPath = url.standardizedFileURL.path
        let prefix = resourcePath.hasSuffix("/") ? resourcePath : resourcePath + "/"
        guard videoPath.hasPrefix(prefix) else { return nil }
        return String(videoPath.dropFirst(prefix.count))
    }

    private static func uniquePaths(_ paths: [String]) -> [String] {
        var seen = Set<String>()
        return paths.compactMap {
            let normalized = URL(fileURLWithPath: $0).standardizedFileURL.path
            return seen.insert(normalized).inserted ? normalized : nil
        }
    }
}
