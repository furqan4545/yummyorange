import AppKit

/// Tools › Detect Colors: hold something against the top of a MacBook's screen and get its color (ColorTouchSession),
/// and Tools › Detected Colors, every color measured so far (DetectedColorsWindow). No petals.
enum ColorTouchModule: FeatureModule {
    static var commands: [WheelCommand] { [] }
    static let detectTitle = "Detect Colors", detectedTitle = "Detected Colors"

    /// The page while it's open.
    private static var session: ColorTouchSession?

    /// A page that closed without putting the sensors back (a crash, a force quit) is put right now.
    static func appDidLaunch() {
        CTLightSensor.repairAfterCrash()
        CTMotion.repairAfterCrash()
        CTBrightness.repairAfterCrash()
    }

    /// Detect Colors always; Detected Colors once there is a color.
    static func toolItems() -> [NSMenuItem] {
        var items = [ToolsMenu.item(detectTitle) { detect() }]
        if !ColorTouchStore.shared.picks.isEmpty {
            items.append(ToolsMenu.item(detectedTitle) { DetectedColorsWindowController.shared.show() })
        }
        return items
    }

    /// Opens the page on the MacBook's own screen (or brings it back if it's open). esc closes it.
    static func detect() {
        if let s = session { s.bringToFront(); return }
        switch ColorTouchSession.open() {
        case .success(let s):
            s.onClose = { reopen in
                session = nil
                if reopen { DispatchQueue.main.async { detect() } }   // the screen changed size: open again, laid out for it
            }
            session = s
        case .failure(let e):
            NSApp.activate(ignoringOtherApps: true)
            let a = NSAlert()
            a.messageText = e.title; a.informativeText = e.detail
            a.addButton(withTitle: "OK")
            a.runModal()
        }
    }

    static func snapshot(_ id: String, files: [URL], options: ToolOptions) -> NSView? {
        guard id == "detected-colors" else { return nil }
        return DetectedColorsWindowController.snapshotView(dark: options.bool("dark", false), empty: options.bool("empty", false))
    }

    static func selfTest(_ name: String) -> String? {
        #if DEBUG
        return name == "color-touch" ? ColorTouchTests.run() : nil
        #else
        return nil
        #endif
    }
}
