import AppKit

/// Menu-bar controls for the video desktop. The status icon is loaded as a
/// template image so it remains visible on every supported macOS appearance.
final class StatusBarController: NSObject, NSMenuDelegate {
    private static let statusIconSize = NSSize(width: 21, height: 21)
    private static let statusItemLength: CGFloat = 21
    private weak var app: AppDelegate?
    private let statusItem: NSStatusItem
    private let normalStatusIcon: NSImage
    private let awakeStatusIcon: NSImage
    private var keepAwakePresentationTimer: Timer?
    private var lastAwakeIconState: Bool?
    private var enableItem: NSMenuItem!
    private var pauseItem: NSMenuItem!
    private var dockItem: NSMenuItem!
    private var videoMenu: NSMenu!
    private var removeVideoItem: NSMenuItem!
    private var playbackOrderItems: [NSMenuItem] = []
    private var soundItem: NSMenuItem!
    private var keepAwakeOffItem: NSMenuItem!
    private var keepAwakePresetItems: [NSMenuItem] = []
    private var keepAwakeCustomItem: NSMenuItem!
    private var keepAwakeRemainingItem: NSMenuItem!
    private var keepAwakeMenuItem: NSMenuItem!
    private var languageItems: [NSMenuItem] = []

    init(app: AppDelegate) {
        self.app = app
        normalStatusIcon = Self.makeStatusIcon(awake: false)
        awakeStatusIcon = Self.makeStatusIcon(awake: true)
        statusItem = NSStatusBar.system.statusItem(withLength: Self.statusItemLength)
        super.init()
        statusItem.button?.image = normalStatusIcon
        statusItem.button?.imagePosition = .imageOnly
        statusItem.button?.title = ""
        statusItem.button?.toolTip = "VideoWallpaper"
        statusItem.menu = makeMenu()
        startKeepAwakePresentationTimer()
        refreshKeepAwakePresentation()
    }

    deinit {
        keepAwakePresentationTimer?.invalidate()
    }

    func reloadMenu() {
        playbackOrderItems.removeAll()
        keepAwakePresetItems.removeAll()
        languageItems.removeAll()
        statusItem.menu = makeMenu()
        refreshKeepAwakePresentation()
    }

    private func makeMenu() -> NSMenu {
        let menu = NSMenu(title: "VideoWallpaper")
        menu.delegate = self
        // AppKit otherwise re-enables any item whose target responds to its
        // action, overriding the explicit disabled state used below.
        menu.autoenablesItems = false

        let heading = NSMenuItem(title: "VideoWallpaper", action: nil, keyEquivalent: "")
        heading.isEnabled = false
        menu.addItem(heading)

        enableItem = NSMenuItem(title: L("menu.enableWallpaper"),
                                action: #selector(toggleWallpaper), keyEquivalent: "")
        enableItem.target = self
        menu.addItem(enableItem)

        pauseItem = NSMenuItem(title: L("menu.pauseVideo"),
                               action: #selector(togglePlayback), keyEquivalent: "")
        pauseItem.target = self
        menu.addItem(pauseItem)

        menu.addItem(.separator())
        let addVideo = NSMenuItem(title: L("menu.addVideos"),
                                  action: #selector(addVideos), keyEquivalent: "")
        addVideo.target = self
        menu.addItem(addVideo)

        videoMenu = NSMenu(title: L("menu.selectVideo"))
        videoMenu.autoenablesItems = false
        let videoMenuItem = NSMenuItem(title: L("menu.selectVideo"),
                                       action: nil, keyEquivalent: "")
        videoMenuItem.submenu = videoMenu
        menu.addItem(videoMenuItem)

        removeVideoItem = NSMenuItem(title: L("menu.removeVideo"),
                                     action: #selector(removeSelectedVideo), keyEquivalent: "")
        removeVideoItem.target = self
        menu.addItem(removeVideoItem)

        let orderMenu = NSMenu(title: L("menu.playbackOrder"))
        orderMenu.autoenablesItems = false
        for order in VideoPlaybackOrder.allCases {
            let item = NSMenuItem(title: order.displayName,
                                  action: #selector(selectPlaybackOrder(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = order.rawValue
            orderMenu.addItem(item)
            playbackOrderItems.append(item)
        }
        let orderMenuItem = NSMenuItem(title: L("menu.playbackOrder"),
                                       action: nil, keyEquivalent: "")
        orderMenuItem.submenu = orderMenu
        menu.addItem(orderMenuItem)

        soundItem = NSMenuItem(title: L("menu.playSound"),
                               action: #selector(toggleVideoSound), keyEquivalent: "")
        soundItem.target = self
        menu.addItem(soundItem)

        let keepAwakeMenu = NSMenu(title: L("menu.keepAwake"))
        keepAwakeMenu.autoenablesItems = false
        keepAwakeRemainingItem = NSMenuItem(
            title: L("keepAwake.remaining", "00:00"),
            action: nil,
            keyEquivalent: ""
        )
        keepAwakeRemainingItem.isEnabled = false
        keepAwakeRemainingItem.isHidden = true
        keepAwakeMenu.addItem(keepAwakeRemainingItem)
        keepAwakeOffItem = NSMenuItem(title: L("keepAwake.off"),
                                      action: #selector(disableKeepAwake), keyEquivalent: "")
        keepAwakeOffItem.target = self
        keepAwakeMenu.addItem(keepAwakeOffItem)
        keepAwakeMenu.addItem(.separator())
        for preset in KeepAwakePreset.allCases {
            let item = NSMenuItem(title: L(preset.titleKey),
                                  action: #selector(selectKeepAwakeDuration(_:)),
                                  keyEquivalent: "")
            item.target = self
            item.representedObject = NSNumber(value: preset.duration)
            keepAwakeMenu.addItem(item)
            keepAwakePresetItems.append(item)
        }
        keepAwakeCustomItem = NSMenuItem(title: L("keepAwake.custom"),
                                         action: #selector(customKeepAwakeDuration),
                                         keyEquivalent: "")
        keepAwakeCustomItem.target = self
        keepAwakeMenu.addItem(keepAwakeCustomItem)
        keepAwakeMenuItem = NSMenuItem(title: L("menu.keepAwake"),
                                       action: nil, keyEquivalent: "")
        keepAwakeMenuItem.submenu = keepAwakeMenu
        menu.addItem(keepAwakeMenuItem)

        let languageMenu = NSMenu(title: L("menu.language"))
        languageMenu.autoenablesItems = false
        for language in AppLanguage.allCases {
            let item = NSMenuItem(title: L(language.titleKey),
                                  action: #selector(selectLanguage(_:)),
                                  keyEquivalent: "")
            item.target = self
            item.representedObject = language.rawValue
            languageMenu.addItem(item)
            languageItems.append(item)
        }
        let languageMenuItem = NSMenuItem(title: L("menu.language"),
                                          action: nil, keyEquivalent: "")
        languageMenuItem.submenu = languageMenu
        menu.addItem(languageMenuItem)

        let screenSaverItem = NSMenuItem(
            title: L("menu.startScreenSaver"),
            action: #selector(startScreenSaver),
            keyEquivalent: ""
        )
        screenSaverItem.target = self
        menu.addItem(screenSaverItem)

        menu.addItem(.separator())

        dockItem = NSMenuItem(title: L("menu.showDockIcon"),
                              action: #selector(toggleDockIcon), keyEquivalent: "")
        dockItem.target = self
        menu.addItem(dockItem)
        menu.addItem(.separator())

        let quit = NSMenuItem(title: L("menu.quit", "VideoWallpaper"),
                              action: #selector(quitApplication), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        return menu
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        guard let app = app else { return }
        refreshKeepAwakePresentation()
        enableItem.state = app.wallpaper.isEnabled ? .on : .off
        pauseItem.title = app.wallpaper.isPaused
            ? L("menu.continueVideo") : L("menu.pauseVideo")
        pauseItem.isEnabled = app.wallpaper.isEnabled
        rebuildVideoMenu(using: app.videoLibrary)
        removeVideoItem.isEnabled = app.videoLibrary.canRemoveSelectedVideo
        for item in playbackOrderItems {
            item.state = (item.representedObject as? String) == app.videoLibrary.playbackOrder.rawValue
                ? .on : .off
        }
        soundItem.state = app.videoLibrary.soundEnabled ? .on : .off
        let keepAwakeIsActive = app.keepAwake.isActive
        keepAwakeOffItem.state = keepAwakeIsActive ? .off : .on
        for item in keepAwakePresetItems {
            guard let duration = (item.representedObject as? NSNumber)?.doubleValue else {
                item.state = .off
                continue
            }
            let activeDuration = app.keepAwake.activeDuration
            let matches: Bool
            if let activeDuration = activeDuration {
                matches = activeDuration == duration
                    || (duration.isFinite && activeDuration.isFinite
                        && abs(duration - activeDuration) < 0.5)
            } else {
                matches = false
            }
            item.state = keepAwakeIsActive && matches ? .on : .off
        }
        keepAwakeCustomItem.state = keepAwakeIsActive && app.keepAwake.isCustomDuration
            ? .on : .off
        for item in languageItems {
            item.state = (item.representedObject as? String)
                == LocalizationManager.shared.language.rawValue ? .on : .off
        }
        dockItem.state = app.dockIconVisible ? .on : .off
    }

    func refreshKeepAwakePresentation() {
        guard let app = app,
              keepAwakeMenuItem != nil,
              keepAwakeRemainingItem != nil else { return }
        let active = app.keepAwake.isActive
        if lastAwakeIconState != active {
            statusItem.button?.image = active ? awakeStatusIcon : normalStatusIcon
            lastAwakeIconState = active
        }

        guard active else {
            keepAwakeMenuItem.title = L("menu.keepAwake")
            keepAwakeRemainingItem.isHidden = true
            statusItem.button?.toolTip = "VideoWallpaper"
            return
        }
        let formatted: String
        if app.keepAwake.isIndefinite {
            formatted = L("keepAwake.forever")
        } else if let remaining = app.keepAwake.remainingTime {
            formatted = Self.formatRemainingTime(remaining)
        } else {
            formatted = "00:00"
        }
        keepAwakeMenuItem.title = L("keepAwake.menuActive", formatted)
        keepAwakeRemainingItem.title = L("keepAwake.remaining", formatted)
        keepAwakeRemainingItem.isHidden = false
        statusItem.button?.toolTip = L("keepAwake.remaining", formatted)
    }

    private func startKeepAwakePresentationTimer() {
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            self?.refreshKeepAwakePresentation()
        }
        RunLoop.main.add(timer, forMode: .common)
        keepAwakePresentationTimer = timer
    }

    private static func formatRemainingTime(_ interval: TimeInterval) -> String {
        let totalSeconds = max(0, Int(ceil(interval)))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func rebuildVideoMenu(using library: VideoPlaylistStore) {
        videoMenu.removeAllItems()
        let selectedPath = library.selectedVideoURL?.standardizedFileURL.path
        for url in library.availableVideos {
            let item = NSMenuItem(title: url.deletingPathExtension().lastPathComponent,
                                  action: #selector(selectVideo(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = url.standardizedFileURL.path
            item.toolTip = url.path
            item.state = url.standardizedFileURL.path == selectedPath ? .on : .off
            videoMenu.addItem(item)
        }
        if videoMenu.items.isEmpty {
            let empty = NSMenuItem(title: L("menu.noVideos"),
                                   action: nil, keyEquivalent: "")
            empty.isEnabled = false
            videoMenu.addItem(empty)
        }
    }

    @objc private func toggleWallpaper() { app?.toggleWallpaper() }
    @objc private func togglePlayback() { app?.togglePlayback() }
    @objc private func addVideos() { app?.addVideos() }
    @objc private func selectVideo(_ sender: NSMenuItem) {
        guard let path = sender.representedObject as? String else { return }
        app?.selectVideo(URL(fileURLWithPath: path))
    }
    @objc private func removeSelectedVideo() { app?.removeSelectedVideo() }
    @objc private func selectPlaybackOrder(_ sender: NSMenuItem) {
        guard let rawValue = sender.representedObject as? String,
              let order = VideoPlaybackOrder(rawValue: rawValue) else { return }
        app?.setPlaybackOrder(order)
    }
    @objc private func toggleVideoSound() { app?.toggleVideoSound() }
    @objc private func selectKeepAwakeDuration(_ sender: NSMenuItem) {
        guard let duration = (sender.representedObject as? NSNumber)?.doubleValue else {
            return
        }
        app?.setKeepAwakeDuration(duration)
    }
    @objc private func disableKeepAwake() { app?.disableKeepAwake() }
    @objc private func customKeepAwakeDuration() {
        app?.promptForCustomKeepAwakeDuration()
    }
    @objc private func selectLanguage(_ sender: NSMenuItem) {
        guard let rawValue = sender.representedObject as? String,
              let language = AppLanguage(rawValue: rawValue) else { return }
        app?.setLanguage(language)
    }
    @objc private func startScreenSaver() { app?.startScreenSaver() }
    @objc private func toggleDockIcon() {
        guard let app = app else { return }
        app.dockIconVisible.toggle()
    }
    @objc private func quitApplication() { NSApp.terminate(nil) }

    private static func makeStatusIcon(awake: Bool) -> NSImage {
        if let url = Bundle.main.url(forResource: "MenuBarIcon", withExtension: "png"),
           let baseImage = NSImage(contentsOf: url) {
            baseImage.size = statusIconSize
            guard awake else {
                baseImage.isTemplate = true
                return baseImage
            }

            baseImage.isTemplate = false
            let image = NSImage(size: statusIconSize, flipped: false) { rect in
                NSColor.systemBlue.setFill()
                rect.fill()
                baseImage.draw(in: rect, from: .zero, operation: .destinationIn, fraction: 1)
                return true
            }
            image.isTemplate = false
            return image
        }
        return makeFallbackStatusIcon(awake: awake)
    }

    private static func makeFallbackStatusIcon(awake: Bool) -> NSImage {
        let image = NSImage(size: statusIconSize, flipped: false) { _ in
            (awake ? NSColor.systemBlue : NSColor.black).setFill()
            let body = NSBezierPath()
            body.move(to: NSPoint(x: 1.2, y: 9.0))
            body.curve(to: NSPoint(x: 13.1, y: 9.0),
                       controlPoint1: NSPoint(x: 3.2, y: 13.0),
                       controlPoint2: NSPoint(x: 10.4, y: 12.6))
            body.curve(to: NSPoint(x: 1.2, y: 9.0),
                       controlPoint1: NSPoint(x: 10.2, y: 5.4),
                       controlPoint2: NSPoint(x: 3.2, y: 5.2))
            body.fill()

            let tail = NSBezierPath()
            tail.move(to: NSPoint(x: 12.2, y: 9.0))
            tail.line(to: NSPoint(x: 17.0, y: 14.3))
            tail.line(to: NSPoint(x: 15.7, y: 9.0))
            tail.line(to: NSPoint(x: 17.0, y: 3.7))
            tail.close()
            tail.fill()

            let fin = NSBezierPath()
            fin.move(to: NSPoint(x: 6.2, y: 11.4))
            fin.line(to: NSPoint(x: 8.6, y: 16.0))
            fin.line(to: NSPoint(x: 10.4, y: 11.5))
            fin.close()
            fin.fill()
            return true
        }
        image.isTemplate = !awake
        return image
    }
}
