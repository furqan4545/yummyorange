// Detect Colors: the colors you measured, kept until you clear them (Tools › Detected Colors).
import AppKit
import Combine
import IOKit.ps

/// A color you measured.
struct CTPick: Codable, Equatable, Identifiable {
    var r: Double, g: Double, b: Double
    var n: Int
    var when: Date
    /// Read from a screen's own light (a phone, a tablet) rather than off an object.
    var screen: Bool?
    /// What the sensor read for it (How it works shows it beside the color).
    var lx: Double?, ly: Double?, lz: Double?
    var c: CTV3 { (r, g, b) }
    var light: CTV3? { lx.flatMap { x in ly.flatMap { y in lz.map { z in (x, y, z) } } } }
    var id: String { "\(n)-\(when.timeIntervalSinceReferenceDate)" }
    init(_ c: CTV3, n: Int, when: Date, screen: Bool, light: CTV3?) {
        r = c.0; g = c.1; b = c.2; self.n = n; self.when = when; self.screen = screen
        lx = light?.0; ly = light?.1; lz = light?.2
    }
    /// "0012 · Dec 16, 14:05 · from an object"
    var caption: String {
        let df = DateFormatter(); df.dateFormat = "MMM d, HH:mm"
        return String(format: "%04d", n) + " · " + df.string(from: when) + (screen == true ? " · from a screen" : " · from an object")
    }
}

/// Every color measured, oldest first, in the app's settings. Nothing is dropped until Clear (a cap far past any real
/// use keeps the settings file small).
final class ColorTouchStore: ObservableObject {
    /// Self-tests swap in a store of their own, kept in memory.
    static var shared = ColorTouchStore(defaults: .standard)
    static let key = "colortouch.picks", limit = 5000

    @Published private(set) var picks: [CTPick] = []
    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
        if let d = defaults.data(forKey: Self.key), let p = try? JSONDecoder().decode([CTPick].self, from: d) { picks = p }
    }

    @discardableResult
    func add(_ c: CTV3, screen: Bool, light: CTV3?, when: Date = Date()) -> CTPick {
        let p = CTPick(c, n: (picks.map(\.n).max() ?? 0) + 1, when: when, screen: screen, light: light)
        picks.append(p)
        if picks.count > Self.limit { picks.removeFirst(picks.count - Self.limit) }
        save()
        return p
    }
    func remove(_ p: CTPick) { picks.removeAll { $0 == p }; save() }
    func clear() { picks = []; save() }

    private func save() {
        if picks.isEmpty { defaults.removeObject(forKey: Self.key) }
        else if let d = try? JSONEncoder().encode(picks) { defaults.set(d, forKey: Self.key) }
    }
}

/// Whether this Mac is a laptop (it has a battery inside): Detect Colors needs a MacBook's own screen and sensor.
enum CTPower {
    static var isLaptop: Bool {
        guard let info = IOPSCopyPowerSourcesInfo()?.takeRetainedValue(),
              let list = IOPSCopyPowerSourcesList(info)?.takeRetainedValue() as? [CFTypeRef] else { return false }
        return list.contains { src in
            let d = IOPSGetPowerSourceDescription(info, src)?.takeUnretainedValue() as? [String: Any]
            return d?[kIOPSTypeKey] as? String == kIOPSInternalBatteryType
        }
    }
}
