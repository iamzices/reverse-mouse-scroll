import AppKit
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let reverser = ScrollReverser()
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var retryTimer: Timer?

    private var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "enabled") }
        set { UserDefaults.standard.set(newValue, forKey: "enabled") }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Two running copies would cancel each other out.
        if let id = Bundle.main.bundleIdentifier,
           NSRunningApplication.runningApplications(withBundleIdentifier: id).count > 1 {
            NSApp.terminate(nil)
            return
        }

        UserDefaults.standard.register(defaults: ["enabled": true])

        statusItem.button?.image = NSImage(
            systemSymbolName: "computermouse",
            accessibilityDescription: "Reverse Mouse Scroll"
        )
        let menu = NSMenu()
        menu.delegate = self
        statusItem.menu = menu

        reverser.onInterruption = { [weak self] in self?.update() }

        let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary)
        update()
    }

    /// Brings the reverser and the icon in line with the current setting.
    private func update() {
        retryTimer?.invalidate()
        retryTimer = nil

        if !isEnabled {
            reverser.stop()
        } else if !reverser.start() {
            // Waiting for Accessibility access, which macOS doesn't announce.
            retryTimer = .scheduledTimer(withTimeInterval: 1, repeats: false) { [weak self] _ in
                self?.update()
            }
        }
        statusItem.button?.appearsDisabled = !reverser.isRunning
    }

    // MARK: - Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        if !AXIsProcessTrusted() {
            menu.addItem(item("Allow Accessibility Access…", #selector(openAccessibilitySettings)))
            menu.addItem(.separator())
        }
        menu.addItem(item("Reverse Mouse Scroll", #selector(toggleEnabled), isOn: isEnabled))
        menu.addItem(item("Start at Login", #selector(toggleLogin), isOn: SMAppService.mainApp.status == .enabled))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate), keyEquivalent: "q"))
    }

    private func item(_ title: String, _ action: Selector, isOn: Bool = false) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        item.state = isOn ? .on : .off
        return item
    }

    @objc private func toggleEnabled() {
        isEnabled.toggle()
        update()
    }

    @objc private func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled: try service.unregister()
            case .requiresApproval: SMAppService.openSystemSettingsLoginItems()
            default: try service.register()
            }
        } catch {
            NSApp.activate(ignoringOtherApps: true)
            NSApp.presentError(error)
        }
    }

    @objc private func openAccessibilitySettings() {
        let pane = "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        NSWorkspace.shared.open(URL(string: pane)!)
    }
}
