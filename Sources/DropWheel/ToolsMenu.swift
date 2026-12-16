import AppKit

/// The menu bar's Tools submenu: tools that aren't about dragged files (Detect Colors, and those to come). Each module
/// gives its rows through `FeatureModule.toolItems()`; they're asked for again each time the submenu opens, so a row
/// can come with what it needs (Detected Colors, once there is a color). The menu itself keeps one row, Tools, however
/// many tools there are.
final class ToolsMenu: NSObject, NSMenuDelegate {
    /// Menu items hold their target weakly, so the target lives here for good.
    static let shared = ToolsMenu()
    static let title = "Tools"

    /// A row that runs `run` when chosen.
    static func item(_ title: String, _ run: @escaping () -> Void) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: #selector(runTool(_:)), keyEquivalent: "")
        item.target = shared
        item.representedObject = Action(run)
        return item
    }
    private final class Action: NSObject {
        let run: () -> Void
        init(_ run: @escaping () -> Void) { self.run = run }
    }
    /// Not `perform(_:)`: that is NSObject's performSelector:, and the row would send its click there.
    @objc private func runTool(_ sender: NSMenuItem) { (sender.representedObject as? Action)?.run() }

    /// The "Tools" row and its submenu.
    func makeItem() -> NSMenuItem {
        let item = NSMenuItem(title: Self.title, action: nil, keyEquivalent: "")
        let menu = NSMenu(title: Self.title)
        menu.delegate = self
        item.submenu = menu
        update(menu)
        return item
    }

    func menuNeedsUpdate(_ menu: NSMenu) { update(menu) }

    /// The rows every module offers now, in Registry order.
    func update(_ menu: NSMenu) {
        menu.removeAllItems()
        Registry.modules.flatMap { $0.toolItems() }.forEach(menu.addItem)
    }
}

/// No petals: puts the Tools row in the menu-bar menu.
enum ToolsModule: FeatureModule {
    static var commands: [WheelCommand] { [] }
    static func menuItems() -> [NSMenuItem] { [ToolsMenu.shared.makeItem()] }
}
