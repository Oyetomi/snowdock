import AppKit
import Foundation

extension Notification.Name {
    static let snowDockToggle = Notification.Name("dev.oyetomi.snowdock.toggle")
    static let snowDockQuit = Notification.Name("dev.oyetomi.snowdock.quit")
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: NSPanel!
    private var snowView: SnowOverlayView!
    private var engine: SnowEngine!
    private var dogs: DogPackEngine!
    private var statusItem: NSStatusItem!
    private var timer: Timer?

    private var userVisible: Bool = true
    private var targetMode: TargetMode = .allSupportedIDEs
    private var appearanceMode: SnowAppearance = .auto
    private var lastFrameTime: CFTimeInterval = CACurrentMediaTime()
    private var lastThemeCheck: CFTimeInterval = 0
    private var lastTrackCheck: CFTimeInterval = 0
    private var cachedWindow = TrackedWindowState(isActive: false, frameAppKit: nil, appName: "", bundleID: "", statusBarHeight: 27)
    private var targetOpacity: CGFloat = 1.0
    private var currentOpacity: CGFloat = 0.0

    private var headerMenuItem: NSMenuItem!
    private var toggleMenuItem: NSMenuItem!
    private var targetItems: [(TargetMode, NSMenuItem)] = []
    private var intensityItems: [SnowIntensity: NSMenuItem] = [:]
    private var zoneItems: [SnowZone: NSMenuItem] = [:]
    private var appearanceItems: [SnowAppearance: NSMenuItem] = [:]
    private var sculpturesMenuItem: NSMenuItem!
    private var dogsMenuItem: NSMenuItem!
    private var breezeMenuItem: NSMenuItem!

    private let defaults = UserDefaults.standard

    func applicationDidFinishLaunching(_ notification: Notification) {
        let initialSize = CGSize(width: 1200, height: SnowZone.bottomCozy.stripHeight)
        engine = SnowEngine(size: initialSize)
        dogs = DogPackEngine(width: initialSize.width)
        loadPreferences()

        snowView = SnowOverlayView(frame: NSRect(origin: .zero, size: initialSize), engine: engine, dogs: dogs)
        snowView.masterOpacity = 0.0

        panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: initialSize),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.contentView = snowView

        setupMenuBar()
        refreshThemeDetection(force: true)

        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handleToggleNotification),
            name: .snowDockToggle,
            object: nil
        )
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(quitApp),
            name: .snowDockQuit,
            object: nil
        )

        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(workspaceDidActivateApp),
            name: NSWorkspace.didActivateApplicationNotification,
            object: nil
        )

        syncWindowPosition(forceQuery: true)

        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    private func loadPreferences() {
        if let raw = defaults.object(forKey: "intensity") as? Int, let v = SnowIntensity(rawValue: raw) {
            engine.intensity = v
        }
        if let raw = defaults.object(forKey: "snowZone") as? Int, let v = SnowZone(rawValue: raw) {
            engine.zone = v
        }
        if let raw = defaults.object(forKey: "appearance") as? Int, let v = SnowAppearance(rawValue: raw) {
            appearanceMode = v
        }
        if let raw = defaults.string(forKey: "targetMode") {
            targetMode = TargetMode.from(storageValue: raw)
        }
        if defaults.object(forKey: "sculpturesEnabled") != nil {
            engine.sculpturesEnabled = defaults.bool(forKey: "sculpturesEnabled")
        }
        if defaults.object(forKey: "dogsEnabled") != nil {
            dogs.enabled = defaults.bool(forKey: "dogsEnabled")
        }
        if defaults.object(forKey: "cursorBreezeEnabled") != nil {
            engine.cursorBreezeEnabled = defaults.bool(forKey: "cursorBreezeEnabled")
        }
    }

    private func savePreferences() {
        defaults.set(engine.intensity.rawValue, forKey: "intensity")
        defaults.set(engine.zone.rawValue, forKey: "snowZone")
        defaults.set(appearanceMode.rawValue, forKey: "appearance")
        defaults.set(targetMode.storageValue, forKey: "targetMode")
        defaults.set(engine.sculpturesEnabled, forKey: "sculpturesEnabled")
        defaults.set(dogs.enabled, forKey: "dogsEnabled")
        defaults.set(engine.cursorBreezeEnabled, forKey: "cursorBreezeEnabled")
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "❄"
        statusItem.button?.toolTip = "SnowDock — Winter Village, Husky & Golden Retriever for Your IDE"

        let menu = NSMenu()
        headerMenuItem = NSMenuItem(title: "SnowDock — Waiting for IDE…", action: nil, keyEquivalent: "")
        menu.addItem(headerMenuItem)
        menu.addItem(.separator())

        toggleMenuItem = NSMenuItem(title: "Snow Enabled", action: #selector(toggleVisible), keyEquivalent: "")
        toggleMenuItem.target = self
        menu.addItem(toggleMenuItem)

        menu.addItem(.separator())

        // Interactive dog play actions
        let dogPlayActions: [(String, Selector)] = [
            ("⚪ Throw Snowball (Fetch!)", #selector(actThrowSnowball)),
            ("💨 Snow Zoomies!", #selector(actZoomies)),
            ("🐾 Snow Dive (Fox Pounce!)", #selector(actSnowDive)),
            ("🎵 Husky Awoo! (Howl)", #selector(actHowl)),
            ("💤 Cozy Snow Nap", #selector(actNap)),
        ]
        for (title, sel) in dogPlayActions {
            let item = NSMenuItem(title: title, action: sel, keyEquivalent: "")
            item.target = self
            menu.addItem(item)
        }

        menu.addItem(.separator())

        // Target IDE / Editor picker
        let targetSub = NSMenu()
        let autoItem = NSMenuItem(title: "All Supported IDEs & Terminals (Auto)", action: #selector(selectTargetAuto), keyEquivalent: "")
        autoItem.target = self
        targetSub.addItem(autoItem)
        targetItems.append((.allSupportedIDEs, autoItem))

        let anyItem = NSMenuItem(title: "Every macOS App Window", action: #selector(selectTargetAny), keyEquivalent: "")
        anyItem.target = self
        targetSub.addItem(anyItem)
        targetItems.append((.anyApp, anyItem))

        targetSub.addItem(.separator())
        for ide in WindowTracker.supportedIDEs {
            let item = NSMenuItem(title: "Only \(ide.displayName)", action: #selector(selectTargetIDE(_:)), keyEquivalent: "")
            item.representedObject = ide.id
            item.target = self
            targetSub.addItem(item)
            targetItems.append((.specificIDE(ide.id), item))
        }
        let targetRoot = NSMenuItem(title: "Attach To", action: nil, keyEquivalent: "")
        targetRoot.submenu = targetSub
        menu.addItem(targetRoot)

        let zoneSub = NSMenu()
        for z in SnowZone.allCases {
            let item = NSMenuItem(title: z.title, action: #selector(selectZone(_:)), keyEquivalent: "")
            item.tag = z.rawValue
            item.target = self
            zoneSub.addItem(item)
            zoneItems[z] = item
        }
        let zoneRoot = NSMenuItem(title: "Bottom Strip Height", action: nil, keyEquivalent: "")
        zoneRoot.submenu = zoneSub
        menu.addItem(zoneRoot)

        let intensitySub = NSMenu()
        for level in SnowIntensity.allCases {
            let item = NSMenuItem(title: level.title, action: #selector(selectIntensity(_:)), keyEquivalent: "")
            item.tag = level.rawValue
            item.target = self
            intensitySub.addItem(item)
            intensityItems[level] = item
        }
        let intensityRoot = NSMenuItem(title: "Snowfall Intensity", action: nil, keyEquivalent: "")
        intensityRoot.submenu = intensitySub
        menu.addItem(intensityRoot)

        let appearanceSub = NSMenu()
        for mode in [SnowAppearance.auto, SnowAppearance.darkCanvas, SnowAppearance.lightCanvas] {
            let item = NSMenuItem(title: mode.title, action: #selector(selectAppearance(_:)), keyEquivalent: "")
            item.tag = mode.rawValue
            item.target = self
            appearanceSub.addItem(item)
            appearanceItems[mode] = item
        }
        let appearanceRoot = NSMenuItem(title: "Lighting Style", action: nil, keyEquivalent: "")
        appearanceRoot.submenu = appearanceSub
        menu.addItem(appearanceRoot)

        menu.addItem(.separator())

        dogsMenuItem = NSMenuItem(title: "Husky & Golden Retriever", action: #selector(toggleDogs), keyEquivalent: "")
        dogsMenuItem.target = self
        menu.addItem(dogsMenuItem)

        sculpturesMenuItem = NSMenuItem(title: "Snowman, Castle, Igloo & Pines", action: #selector(toggleSculptures), keyEquivalent: "")
        sculpturesMenuItem.target = self
        menu.addItem(sculpturesMenuItem)

        breezeMenuItem = NSMenuItem(title: "Cursor Wind Swirl", action: #selector(toggleBreeze), keyEquivalent: "")
        breezeMenuItem.target = self
        menu.addItem(breezeMenuItem)

        menu.addItem(.separator())
        let quitItem = NSMenuItem(title: "Quit SnowDock", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
        updateMenuStates()
    }

    private func updateMenuStates() {
        toggleMenuItem.state = userVisible ? .on : .off
        statusItem.button?.appearsDisabled = !userVisible
        for (mode, item) in targetItems { item.state = (targetMode == mode) ? .on : .off }
        for (k, item) in intensityItems { item.state = (engine.intensity == k) ? .on : .off }
        for (k, item) in zoneItems { item.state = (engine.zone == k) ? .on : .off }
        for (k, item) in appearanceItems { item.state = (appearanceMode == k) ? .on : .off }
        dogsMenuItem.state = dogs.enabled ? .on : .off
        sculpturesMenuItem.state = engine.sculpturesEnabled ? .on : .off
        breezeMenuItem.state = engine.cursorBreezeEnabled ? .on : .off
    }

    private func refreshThemeDetection(force: Bool = false) {
        let now = CACurrentMediaTime()
        guard force || now - lastThemeCheck > 2.5 else { return }
        lastThemeCheck = now

        switch appearanceMode {
        case .auto:
            snowView.isLightTheme = WindowTracker.detectLightTheme(activeBundleID: cachedWindow.bundleID)
        case .darkCanvas:
            snowView.isLightTheme = false
        case .lightCanvas:
            snowView.isLightTheme = true
        }
    }

    private func syncWindowPosition(forceQuery: Bool = false) {
        let now = CACurrentMediaTime()
        let pollInterval: CFTimeInterval = (userVisible && cachedWindow.isActive) ? 0.05 : 0.35
        if forceQuery || now - lastTrackCheck >= pollInterval {
            lastTrackCheck = now
            let next = WindowTracker.currentWindowState(targetMode: targetMode)
            if next.appName != cachedWindow.appName || next.isActive != cachedWindow.isActive {
                headerMenuItem.title = next.isActive
                    ? "SnowDock — Active on \(next.appName)"
                    : "SnowDock — Waiting for IDE…"
            }
            cachedWindow = next
        }

        let shouldShow = userVisible && cachedWindow.isActive && cachedWindow.frameAppKit != nil
        targetOpacity = shouldShow ? 1.0 : 0.0

        guard let winFrame = cachedWindow.frameAppKit, shouldShow else {
            return
        }

        engine.statusBarHeight = cachedWindow.statusBarHeight
        let h = min(engine.zone.stripHeight, max(winFrame.height * 0.36, 90.0))
        let targetFrame = NSRect(
            x: round(winFrame.minX),
            y: round(winFrame.minY),
            width: round(winFrame.width),
            height: round(h)
        )

        if panel.frame != targetFrame {
            panel.setFrame(targetFrame, display: false)
            snowView.frame = NSRect(origin: .zero, size: targetFrame.size)
            engine.resize(to: targetFrame.size)
            dogs.resize(to: targetFrame.size.width)
        }
        if !panel.isVisible {
            panel.orderFront(nil)
        }
    }

    private func tick() {
        let now = CACurrentMediaTime()
        let dt = CGFloat(now - lastFrameTime)
        lastFrameTime = now

        syncWindowPosition(forceQuery: false)

        let fadeSpeed: CGFloat = (targetOpacity > currentOpacity) ? 4.5 : 8.0
        currentOpacity += (targetOpacity - currentOpacity) * min(1.0, dt * fadeSpeed)
        if abs(targetOpacity - currentOpacity) < 0.01 {
            currentOpacity = targetOpacity
        }

        if currentOpacity <= 0.01 {
            if panel.isVisible {
                panel.orderOut(nil)
            }
            return
        }

        refreshThemeDetection(force: false)

        let mouseScreen = NSEvent.mouseLocation
        let localMouse: CGPoint?
        if panel.frame.contains(mouseScreen) {
            localMouse = CGPoint(x: mouseScreen.x - panel.frame.minX, y: mouseScreen.y - panel.frame.minY)
        } else {
            localMouse = nil
        }

        engine.step(dt: dt, cursorLocal: localMouse)
        dogs.step(dt: dt) { u in engine.frontSurfaceY(atNorm: u) }
        snowView.masterOpacity = currentOpacity
        snowView.needsDisplay = true
    }

    @objc private func workspaceDidActivateApp() {
        syncWindowPosition(forceQuery: true)
    }

    @objc private func handleToggleNotification() {
        toggleVisible()
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        toggleVisible()
        return false
    }

    @objc private func toggleVisible() {
        userVisible.toggle()
        updateMenuStates()
        syncWindowPosition(forceQuery: true)
    }

    @objc private func selectTargetAuto() {
        targetMode = .allSupportedIDEs
        savePreferences()
        updateMenuStates()
        syncWindowPosition(forceQuery: true)
    }

    @objc private func selectTargetAny() {
        targetMode = .anyApp
        savePreferences()
        updateMenuStates()
        syncWindowPosition(forceQuery: true)
    }

    @objc private func selectTargetIDE(_ sender: NSMenuItem) {
        if let id = sender.representedObject as? String {
            targetMode = .specificIDE(id)
            savePreferences()
            updateMenuStates()
            syncWindowPosition(forceQuery: true)
        }
    }

    @objc private func actThrowSnowball() {
        dogs.triggerThrowSnowball { u in engine.frontSurfaceY(atNorm: u) }
    }

    @objc private func actZoomies() { dogs.triggerZoomies() }
    @objc private func actSnowDive() { dogs.triggerSnowDive() }
    @objc private func actHowl() { dogs.triggerHuskyHowl() }
    @objc private func actNap() { dogs.triggerCozyNap() }

    @objc private func selectZone(_ sender: NSMenuItem) {
        if let z = SnowZone(rawValue: sender.tag) {
            engine.zone = z
            savePreferences()
            updateMenuStates()
            syncWindowPosition(forceQuery: true)
        }
    }

    @objc private func selectIntensity(_ sender: NSMenuItem) {
        if let v = SnowIntensity(rawValue: sender.tag) {
            engine.intensity = v
            savePreferences()
            updateMenuStates()
        }
    }

    @objc private func selectAppearance(_ sender: NSMenuItem) {
        if let v = SnowAppearance(rawValue: sender.tag) {
            appearanceMode = v
            savePreferences()
            refreshThemeDetection(force: true)
            updateMenuStates()
        }
    }

    @objc private func toggleDogs() {
        dogs.enabled.toggle()
        savePreferences()
        updateMenuStates()
    }

    @objc private func toggleSculptures() {
        engine.sculpturesEnabled.toggle()
        savePreferences()
        updateMenuStates()
    }

    @objc private func toggleBreeze() {
        engine.cursorBreezeEnabled.toggle()
        savePreferences()
        updateMenuStates()
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
