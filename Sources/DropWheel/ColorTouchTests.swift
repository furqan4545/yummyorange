#if DEBUG
// Self-tests: built into debug builds only (Tests/test.sh); the shipped app leaves them out.
import AppKit

/// `--selftest color-touch`: Detect Colors' color math (white paper reads white, a screen's own light keeps its color,
/// room light is told apart from a screen's, small text reads on every color), the kept colors (Detected Colors) and
/// the Tools submenu. Nothing here opens the page, reads a sensor or touches the real settings: the colors live in a
/// store of the test's own, in memory.
enum ColorTouchTests {
    typealias Checker = ResultsShelfTests.Checker

    static func run() -> String {
        let c = Checker()
        let saved = ColorTouchStore.shared
        ColorTouchStore.shared = ColorTouchStore(defaults: SettingsMemoryStore())
        defer { ColorTouchStore.shared = saved }
        math(c)
        steadiness(c)
        store(c)
        tools(c)
        return c.report("color-touch")
    }

    /// sRGB (0…1) to CIE XYZ, D65, scaled so white's Y is 100.
    static func xyz(_ hex: Int) -> CTV3 {
        let (r, g, b) = CTColor.linV((Double((hex >> 16) & 255) / 255, Double((hex >> 8) & 255) / 255, Double(hex & 255) / 255))
        return (100 * (0.4124 * r + 0.3576 * g + 0.1805 * b), 100 * (0.2126 * r + 0.7152 * g + 0.0722 * b),
                100 * (0.0193 * r + 0.1192 * g + 0.9505 * b))
    }

    /// The scan's end-of-scan judgment and the motion check, which decide whether a reading is kept or thrown away.
    static func steadiness(_ c: Checker) {
        let ref = CTColor.factoryWhite, room: CTV3 = (30, 31, 25)
        func plus(_ a: CTV3, _ k: Double) -> CTV3 { (room.0 + a.0 * k, room.1 + a.1 * k, room.2 + a.2 * k) }
        let orange: CTV3 = (420, 360, 180), blue: CTV3 = (180, 200, 520)
        let still = CTColor.settle(w1: plus(orange, 1), b: room, w2: plus(orange, 0.98), ref: ref)
        c.check("held still: kept, the two whites averaged", !still.moved && abs(still.bounce.1 - 356.4) < 0.01, String(format: "%.2f", still.bounce.1))
        let away = CTColor.settle(w1: plus(orange, 1), b: room, w2: plus(orange, 0.55), ref: ref)
        c.check("came off the glass a little (same color, darker): kept, with the closer reading", !away.moved && abs(away.bounce.1 - 360) < 0.01,
                String(format: "%.2f", away.bounce.1))
        let closer = CTColor.settle(w1: plus(orange, 0.5), b: room, w2: plus(orange, 1), ref: ref)
        c.check("pressed closer during the scan: kept, with the closer reading", !closer.moved && abs(closer.bounce.1 - 360) < 0.01)
        let slid = CTColor.settle(w1: plus(orange, 1), b: room, w2: plus(blue, 0.6), ref: ref)
        c.check("slid onto something else (the color changed): measured again", slid.moved)
        let gone = CTColor.settle(w1: plus(orange, 1), b: room, w2: plus(orange, 0.02), ref: ref)
        c.check("taken away during the scan (almost nothing came back the second time): measured again", gone.moved)

        // The motion check, fed as the accelerometer would at 100 readings a second.
        let m = CTMotion(), t0 = Date()
        var at = 0.0, said: [Bool] = []
        func run(_ seconds: Double, _ shake: Double) {
            for i in 0..<Int(seconds * 100) {
                let s = shake * (i % 2 == 0 ? 1 : -1)
                m.feed((0.01 + s, 0.02 - s, -1 + s)); at += 0.01
                said.append(m.moving(t0.addingTimeInterval(at)))
            }
        }
        run(1, 0)
        c.check("a Mac sitting on the table isn't moving", !said.contains(true))
        said = []; run(0.25, 0.4); run(1, 0)
        c.check("a push on the lid (a quarter-second jolt) isn't moving", !said.contains(true))
        said = []; run(1.5, 0.3)
        c.check("carried or shaken for a second and a half: moving", said.suffix(20).allSatisfy { $0 })
        said = []; run(2, 0)
        c.check("set down again: not moving", said.last == false)
    }

    static func math(_ c: Checker) {
        c.check("white paper, bounced back like the reference white, reads #FFFFFF",
                CTColor.hex(CTColor.rgb(CTColor.factoryWhite, ref: CTColor.factoryWhite)) == "#FFFFFF")
        let half = (CTColor.factoryWhite.0 / 2, CTColor.factoryWhite.1 / 2, CTColor.factoryWhite.2 / 2)
        c.check("half as much light back reads a neutral gray", {
            let g = CTColor.rgb(half, ref: CTColor.factoryWhite)
            return abs(g.0 - g.1) < 0.01 && abs(g.1 - g.2) < 0.01 && g.1 > 0.6 && g.1 < 0.8
        }())
        for hex in [0xFF69B4, 0x2060FF, 0xFFC0CB, 0x00FF00, 0xFFFFFF] {
            let back = CTColor.hex(CTColor.screenRGB(xyz(hex)))
            c.check("a screen showing \(String(format: "#%06X", hex)) at full brightness reads the same", back == String(format: "#%06X", hex), back)
        }
        c.check("a screen's color is kept whatever its brightness",
                CTColor.hex(CTColor.screenRGB({ let v = xyz(0xFF69B4); return (v.0 * 0.3, v.1 * 0.3, v.2 * 0.3) }())) == "#FF69B4")
        let room: CTV3 = (229.9, 211.9, 95.4)          // a warm lamp, as the sensor read it on an M5 Pro
        for (name, light) in [("a warm lamp", room), ("daylight", xyz(0xFFFFFF))] {
            let off = CTColor.offWhite(light) ?? 1
            c.check("\(name) sits on the line of white lights", off < 0.012, String(format: "%.4f", off))
        }
        for hex in [0xFF69B4, 0xFFC0CB, 0x2060E0] {
            let off = CTColor.offWhite(xyz(hex)) ?? 0
            c.check("light from a screen showing \(String(format: "#%06X", hex)) is told apart from a lamp's", off > 0.012, String(format: "%.4f", off))
        }
        // Small text over any color: 4.5:1 (the tinted ink alone reaches only about 4:1 on some greens and reds).
        var worst = 99.0, worstAt = ""
        for r in stride(from: 0, through: 255, by: 17) { for g in stride(from: 0, through: 255, by: 17) { for b in stride(from: 0, through: 255, by: 17) {
            let bg = (Double(r) / 255, Double(g) / 255, Double(b) / 255)
            let k = CTColor.contrast(bg, CTColor.smallInk(bg))
            if k < worst { worst = k; worstAt = CTColor.hex(bg) }
        } } }
        c.check("small text on every color reaches 4.5:1", worst >= 4.5, String(format: "%.2f:1 on %@", worst, worstAt))
    }

    static func store(_ c: Checker) {
        let defaults = SettingsMemoryStore()
        let s = ColorTouchStore(defaults: defaults)
        let a = s.add((0.82, 0.149, 0.224), screen: false, light: (57.2, 33.0, 13.2))
        let b = s.add((1, 0.412, 0.706), screen: true, light: nil)
        c.check("colors are numbered in order", a.n == 1 && b.n == 2 && s.picks.count == 2)
        c.check("a color says where it came from", a.caption.hasSuffix("from an object") && b.caption.hasSuffix("from a screen"), b.caption)
        c.check("a color keeps what the sensor read for it", a.light.map { $0 == (57.2, 33.0, 13.2) } ?? false)
        let again = ColorTouchStore(defaults: defaults)
        c.check("the colors are kept for next time", again.picks == s.picks)
        for i in 0..<70 { s.add((Double(i) / 70, 0.5, 0.5), screen: false, light: nil) }
        c.check("dozens of colors are all kept (nothing drops off after 60)", ColorTouchStore(defaults: defaults).picks.count == 72)
        s.remove(a)
        c.check("Delete removes one color", !s.picks.contains(a) && s.picks.count == 71)
        c.check("a new color after a delete still gets a new number", s.add((0, 0, 0), screen: false, light: nil).n == 73)
        s.clear()
        c.check("Clear removes them all, for next time too", s.picks.isEmpty && ColorTouchStore(defaults: defaults).picks.isEmpty
                && defaults.object(forKey: ColorTouchStore.key) == nil)
    }

    static func tools(_ c: Checker) {
        let item = ToolsMenu.shared.makeItem()
        func titles() -> [String] {
            guard let m = item.submenu else { return [] }
            m.delegate?.menuNeedsUpdate?(m)
            return m.items.map(\.title)
        }
        c.check("the menu has one Tools row with a submenu", item.title == "Tools" && item.submenu != nil)
        c.check("with no colors yet, Tools offers Detect Colors only", titles() == [ColorTouchModule.detectTitle], titles().joined(separator: " | "))
        ColorTouchStore.shared.add((0.5, 0.5, 0.5), screen: false, light: nil)
        c.check("once a color is measured, Detected Colors joins it", titles() == [ColorTouchModule.detectTitle, ColorTouchModule.detectedTitle],
                titles().joined(separator: " | "))
        ColorTouchStore.shared.clear()
        c.check("after Clear, Detected Colors goes again", titles() == [ColorTouchModule.detectTitle])
        c.check("every Tools row can be chosen", item.submenu?.items.allSatisfy { $0.target != nil && $0.action != nil } ?? false)
        // Choosing a row runs it: the click goes through AppKit the way the menu sends it, not a direct call.
        var ran = 0
        let row = ToolsMenu.item("Test") { ran += 1 }
        let menu = NSMenu()
        menu.addItem(row)
        menu.performActionForItem(at: 0)
        c.check("choosing a Tools row runs its tool", ran == 1, "ran \(ran) times")
        c.check("the row's action is ToolsMenu's own, not NSObject's perform(_:)",
                row.action.map(NSStringFromSelector) == "runTool:", row.action.map(NSStringFromSelector) ?? "nil")
    }
}
#endif
