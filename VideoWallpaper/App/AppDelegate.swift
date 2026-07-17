import AppKit

/// Minimal menu-bar application dedicated to one job: keeping native video
/// windows attached to the macOS desktop.
@main
final class AppDelegate: NSObject, NSApplicationDelegate {
    private static var shared: AppDelegate!

    static func main() {
        let application = NSApplication.shared
        shared = AppDelegate()
        application.delegate = shared
        application.run()
    }

    private(set) var wallpaper = WallpaperWindowController()
    private(set) var videoLibrary = VideoPlaylistStore()
    private(set) var keepAwake = KeepAwakeController()
    private var statusBar: StatusBarController!
    private let dockPreferenceKey = "Sharks3DVideoWallpaperShowDockIcon"

    var dockIconVisible: Bool {
        get { UserDefaults.standard.bool(forKey: dockPreferenceKey) }
        set {
            UserDefaults.standard.set(newValue, forKey: dockPreferenceKey)
            applyDockIconVisibility()
        }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        applyDockIconVisibility()
        statusBar = StatusBarController(app: self)

        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(screenConfigurationChanged),
                           name: NSApplication.didChangeScreenParametersNotification,
                           object: nil)
        center.addObserver(self, selector: #selector(applicationVisibilityChanged),
                           name: NSApplication.didUnhideNotification, object: nil)
        center.addObserver(self, selector: #selector(applicationVisibilityChanged),
                           name: NSApplication.didResignActiveNotification, object: nil)

        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(activeSpaceChanged),
            name: NSWorkspace.activeSpaceDidChangeNotification,
            object: nil
        )
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(systemDidWake),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )

        if !wallpaper.start(videoURLs: videoLibrary.playbackURLs(),
                            playbackOrder: videoLibrary.playbackOrder,
                            soundEnabled: videoLibrary.soundEnabled) {
            let alert = NSAlert()
            alert.messageText = L("alert.noVideos.title")
            alert.informativeText = L("alert.noVideos.message")
            alert.alertStyle = .critical
            alert.runModal()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        keepAwake.deactivate()
        wallpaper.stop()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }

    func toggleWallpaper() {
        if wallpaper.isEnabled {
            wallpaper.stop()
        } else {
            _ = wallpaper.start(videoURLs: videoLibrary.playbackURLs(),
                                playbackOrder: videoLibrary.playbackOrder,
                                soundEnabled: videoLibrary.soundEnabled)
        }
    }

    func togglePlayback() {
        wallpaper.setPaused(!wallpaper.isPaused)
    }

    func addVideos() {
        let panel = NSOpenPanel()
        panel.title = L("addVideos.title")
        panel.prompt = L("addVideos.prompt")
        panel.allowedFileTypes = ["mp4", "mov", "m4v"]
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        NSApp.activate(ignoringOtherApps: true)
        guard panel.runModal() == .OK else { return }
        videoLibrary.add(panel.urls)
        applyVideoLibrary()
    }

    func selectVideo(_ url: URL) {
        videoLibrary.select(url)
        applyVideoLibrary()
    }

    func removeSelectedVideo() {
        guard videoLibrary.canRemoveSelectedVideo,
              let selected = videoLibrary.selectedVideoURL else { return }
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = L(
            "removeVideo.confirm.title",
            selected.deletingPathExtension().lastPathComponent
        )
        alert.informativeText = L("removeVideo.confirm.message")
        alert.alertStyle = .warning
        alert.addButton(withTitle: L("removeVideo.confirm.remove"))
        alert.addButton(withTitle: L("common.cancel"))
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        if videoLibrary.removeSelectedVideo() {
            applyVideoLibrary()
        }
    }

    func setPlaybackOrder(_ order: VideoPlaybackOrder) {
        videoLibrary.setPlaybackOrder(order)
        wallpaper.setPlaybackOrder(order)
    }

    func toggleVideoSound() {
        let enabled = !videoLibrary.soundEnabled
        videoLibrary.setSoundEnabled(enabled)
        wallpaper.setSoundEnabled(enabled)
    }

    func setKeepAwakeDuration(_ duration: TimeInterval) {
        keepAwake.activate(for: duration)
        statusBar.refreshKeepAwakePresentation()
    }

    func disableKeepAwake() {
        keepAwake.deactivate()
        statusBar.refreshKeepAwakePresentation()
    }

    func promptForCustomKeepAwakeDuration() {
        NSApp.activate(ignoringOtherApps: true)
        let input = NSTextField(string: "60")
        input.frame = NSRect(x: 0, y: 0, width: 240, height: 24)

        let alert = NSAlert()
        alert.messageText = L("keepAwake.custom.title")
        alert.informativeText = L("keepAwake.custom.message")
        alert.accessoryView = input
        alert.addButton(withTitle: L("keepAwake.start"))
        alert.addButton(withTitle: L("common.cancel"))
        guard alert.runModal() == .alertFirstButtonReturn else { return }

        let trimmed = input.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let minutes = Int(trimmed), (1...10080).contains(minutes) else {
            let invalid = NSAlert()
            invalid.messageText = L("keepAwake.custom.invalid.title")
            invalid.informativeText = L("keepAwake.custom.invalid.message")
            invalid.alertStyle = .warning
            invalid.runModal()
            return
        }
        keepAwake.activate(for: TimeInterval(minutes * 60))
        statusBar.refreshKeepAwakePresentation()
    }

    func startScreenSaver() {
        let screenSaverURL = URL(
            fileURLWithPath: "/System/Library/CoreServices/ScreenSaverEngine.app",
            isDirectory: true
        )
        let configuration = NSWorkspace.OpenConfiguration()
        NSWorkspace.shared.openApplication(
            at: screenSaverURL,
            configuration: configuration
        ) { _, error in
            guard let error = error else { return }
            DispatchQueue.main.async {
                let alert = NSAlert()
                alert.messageText = L("screenSaver.error.title")
                alert.informativeText = L("screenSaver.error.message", error.localizedDescription)
                alert.alertStyle = .warning
                alert.runModal()
            }
        }
    }

    func setLanguage(_ language: AppLanguage) {
        LocalizationManager.shared.setLanguage(language)
        statusBar.reloadMenu()
    }

    private func applyVideoLibrary() {
        guard wallpaper.isEnabled else { return }
        wallpaper.updatePlaylist(videoURLs: videoLibrary.playbackURLs(),
                                 playbackOrder: videoLibrary.playbackOrder)
    }

    private func applyDockIconVisibility() {
        NSApp.setActivationPolicy(dockIconVisible ? .regular : .accessory)
        wallpaper.reattach()
    }

    @objc private func screenConfigurationChanged() {
        wallpaper.rebuildForCurrentScreens()
    }

    @objc private func activeSpaceChanged() {
        wallpaper.reattach()
    }

    @objc private func applicationVisibilityChanged() {
        wallpaper.reattach()
    }

    @objc private func systemDidWake() {
        wallpaper.reattach()
    }
}
