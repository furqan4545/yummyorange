// Color Touch: the color math. From light bounced back into the sensor (CIE X, Y, Z) to sRGB, and the text color
// that reads on any color.
//
// Based on nocamera by Cody Collier (https://github.com/os6/nocamera), MIT License, Copyright (c) 2026 Cody Collier.
// The full license is in LICENSE-nocamera.
import AppKit

typealias CTV3 = (Double, Double, Double)

enum CTColor {
    /// A white object lit by the scan, as the sensor reads it: measured on an M5 Max MacBook Pro by nocamera's author.
    /// Press W in Color Touch to measure your own white; it's saved for this Mac.
    static let factoryWhite: CTV3 = (641.7, 674.2, 712.8)

    static func lin(_ c: Double) -> Double { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
    static func gam(_ v: Double) -> Double {
        let c = max(0, min(1, v))
        return c <= 0.0031308 ? 12.92 * c : 1.055 * pow(c, 1 / 2.4) - 0.055
    }
    static func linV(_ c: CTV3) -> CTV3 { (lin(c.0), lin(c.1), lin(c.2)) }

    /// The bounced light, each of X, Y and Z divided by white's, so white paper comes out white (D65), to sRGB. A
    /// reading brighter than white (something held closer than the white was) is scaled down to white's brightness.
    static func rgb(_ d: CTV3, ref: CTV3) -> CTV3 {
        var X = d.0 / ref.0 * 0.9505, Y = d.1 / ref.1, Z = d.2 / ref.2 * 1.089
        let top = max(X / 0.9505, Y, Z / 1.089)
        if top > 1 { X /= top; Y /= top; Z /= top }
        return (gam(3.2406 * X - 1.5372 * Y - 0.4986 * Z),
                gam(-0.9689 * X + 1.8758 * Y + 0.0415 * Z),
                gam(0.0557 * X - 0.2040 * Y + 1.0570 * Z))
    }

    /// A screen's own light (a phone, a tablet) to sRGB: its color as the screen shows it, at full brightness. How
    /// bright the screen is set can't be told apart from how light the color is, so the brightest channel is set to
    /// full; the hue and saturation are what was measured.
    static func screenRGB(_ e: CTV3) -> CTV3 {
        var r = max(0, 3.2406 * e.0 - 1.5372 * e.1 - 0.4986 * e.2)
        var g = max(0, -0.9689 * e.0 + 1.8758 * e.1 + 0.0415 * e.2)
        var b = max(0, 0.0557 * e.0 - 0.2040 * e.1 + 1.0570 * e.2)
        let top = max(r, g, b)
        guard top > 0 else { return (0, 0, 0) }
        r /= top; g /= top; b /= top
        return (gam(r), gam(g), gam(b))
    }

    /// The color of a light as CIE 1960 u, v (its brightness left out).
    static func uv60(_ v: CTV3) -> (Double, Double)? {
        let d = v.0 + 15 * v.1 + 3 * v.2
        guard v.1 > 0, d > 1e-6 else { return nil }
        return (4 * v.0 / d, 6 * v.1 / d)
    }
    /// How different two lights' colors are (CIE 1960 uv distance). About 0.005 is just visible.
    /// The light that bounced back, from the scan's two white readings and the black one in between, and whether the
    /// thing held up moved. The two whites should agree. If they don't but have the same color, it only came closer or
    /// went a little away: the brighter (closer) one is kept and it counts as steady. If the color changed, it moved.
    static func settle(w1: CTV3, b: CTV3, w2: CTV3, ref: CTV3, floor: Double = 0.07) -> (bounce: CTV3, moved: Bool) {
        func less(_ w: CTV3) -> CTV3 { (max(w.0 - b.0, 0), max(w.1 - b.1, 0), max(w.2 - b.2, 0)) }
        let d1 = less(w1), d2 = less(w2), mean = ((d1.0 + d2.0) / 2, (d1.1 + d2.1) / 2, (d1.2 + d2.2) / 2)
        let drift = abs(w1.1 - w2.1) / max(mean.1, 1e-6)
        guard drift > 0.3 else { return (mean, false) }
        if d1.1 > ref.1 * floor, d2.1 > ref.1 * floor, let gap = uvDistance(d1, d2), gap < 0.012 { return (d1.1 >= d2.1 ? d1 : d2, false) }
        return (mean, true)
    }

    static func uvDistance(_ a: CTV3, _ b: CTV3) -> Double? {
        guard let p = uv60(a), let q = uv60(b) else { return nil }
        return hypot(p.0 - q.0, p.1 - q.1)
    }
    /// How far a light's color is from the line of white lights (the Planckian locus, 1000 to 15000 K: candles, bulbs,
    /// daylight). Room lamps sit within about 0.01 of it; a pink or blue picture on a phone is far off it.
    static func offWhite(_ v: CTV3) -> Double? {
        guard let p = uv60(v) else { return nil }
        var best = Double.infinity, T = 1000.0
        while T <= 15000 {   // Krystek's approximation of the locus
            let u = (0.860117757 + 1.54118254e-4 * T + 1.28641212e-7 * T * T) / (1 + 8.42420235e-4 * T + 7.08145163e-7 * T * T)
            let w = (0.317398726 + 4.22806245e-5 * T + 4.20481691e-8 * T * T) / (1 - 2.89741816e-5 * T + 1.61456053e-7 * T * T)
            best = min(best, hypot(p.0 - u, p.1 - w))
            T *= 1.03
        }
        return best
    }

    static func oklab(_ c: CTV3) -> CTV3 {
        let (r, g, b) = (lin(c.0), lin(c.1), lin(c.2))
        let l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
        let m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
        let s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
        return (0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
                1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
                0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s)
    }
    static func fromOklab(_ L: Double, _ a: Double, _ b: Double) -> CTV3 {
        let l = pow(L + 0.3963377774 * a + 0.2158037573 * b, 3)
        let m = pow(L - 0.1055613458 * a - 0.0638541728 * b, 3)
        let s = pow(L - 0.0894841775 * a - 1.2914855480 * b, 3)
        return (gam(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
                gam(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
                gam(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s))
    }

    static func byte(_ v: Double) -> Int { Int((max(0, min(1, v)) * 255).rounded()) }
    static func hex(_ c: CTV3) -> String { String(format: "#%02X%02X%02X", byte(c.0), byte(c.1), byte(c.2)) }
    static func rgbText(_ c: CTV3) -> String { "rgb(\(byte(c.0)), \(byte(c.1)), \(byte(c.2)))" }
    static func oklch(_ c: CTV3) -> String {
        let (L, A, B) = oklab(c)
        let h = (atan2(B, A) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
        return String(format: "oklch(%.1f%% %.3f %.1f)", L * 100, hypot(A, B), h)
    }
    /// What C cycles through, and what is copied.
    static let formats: [(CTV3) -> String] = [hex, rgbText, oklch]

    static func luma(_ c: CTV3) -> Double { 0.2126 * lin(c.0) + 0.7152 * lin(c.1) + 0.0722 * lin(c.2) }
    static func contrast(_ a: CTV3, _ b: CTV3) -> Double {
        let x = luma(a), y = luma(b)
        return (max(x, y) + 0.05) / (min(x, y) + 0.05)
    }
    /// The text color for a color: its own hue, very dark or nearly white, whichever reads better on it. On every
    /// color the better of the two has at least 4:1 contrast.
    static func inkFor(_ c: CTV3, dark: Bool) -> CTV3 {
        let (L, a, b) = oklab(c), C = hypot(a, b), h = atan2(b, a)
        let (L2, C2) = dark ? (min(0.3, max(0.2, L - 0.5)), min(C * 0.75, 0.09)) : (0.975, min(C * 0.3, 0.03))
        return fromOklab(L2, C2 * cos(h), C2 * sin(h))
    }
    /// The text color for small text (up to 17 pt) on a color: the tinted ink where it reaches 4.5:1, else black or
    /// white, whichever reads better (at least 4.58:1 on any color).
    static func smallInk(_ c: CTV3) -> CTV3 {
        let k = ink(c)
        if contrast(c, k) >= 4.5 { return k }
        return contrast(c, (0, 0, 0)) >= contrast(c, (1, 1, 1)) ? (0, 0, 0) : (1, 1, 1)
    }
    static func isLight(_ c: CTV3) -> Bool { contrast(c, inkFor(c, dark: true)) >= contrast(c, inkFor(c, dark: false)) }
    static func ink(_ c: CTV3) -> CTV3 { inkFor(c, dark: isLight(c)) }

    static func ns(_ c: CTV3, _ a: CGFloat = 1) -> NSColor { NSColor(srgbRed: c.0, green: c.1, blue: c.2, alpha: a) }
    static func mean(_ a: [CTV3]) -> CTV3 {
        let n = Double(max(a.count, 1))
        return (a.reduce(0) { $0 + $1.0 } / n, a.reduce(0) { $0 + $1.1 } / n, a.reduce(0) { $0 + $1.2 } / n)
    }
    /// The color temperature of a light (McCamy's formula), for the live line in "How it works".
    static func kelvin(_ v: CTV3) -> Double? {
        let sum = v.0 + v.1 + v.2
        guard sum > 0.5 else { return nil }
        let x = v.0 / sum, y = v.1 / sum, n = (x - 0.3320) / (0.1858 - y)
        return ((449.0 * n + 3525.0) * n + 6823.3) * n + 5520.33
    }
}
