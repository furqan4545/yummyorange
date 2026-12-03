import CoreGraphics
import CoreText
import Foundation
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

/// What the small window says, as a colour: the last copy (no colour), on its way, there, held back, or not sent.
enum Tone: Equatable {
    case idle, sending, done, waiting, failed
    /// Apple's dark-appearance system colours: blue, green, orange, red. At rest, a cool grey.
    var rgb: (r: CGFloat, g: CGFloat, b: CGFloat) {
        switch self {
        case .idle: (0.60, 0.64, 0.72)
        case .sending: (0.04, 0.52, 1.0)
        case .done: (0.19, 0.82, 0.35)
        case .waiting: (1.0, 0.62, 0.04)
        case .failed: (1.0, 0.27, 0.23)
        }
    }
}

/// One frame of the small window, drawn by hand because Picture in Picture shows video frames, not views:
/// smoked glass lit from the top left with a bright top edge, a glass bead holding the symbol (a ring round it for progress),
/// the title and a detail line. When something happens, light sweeps across the glass and the bead's colour blooms, then settles.
/// Core Graphics and Core Text only, so the same drawing can be checked on a Mac.
struct Glass: Equatable {
    var title: String, detail: String, symbol: String, progress: Double?, tone: Tone

    /// Where an animation is at this frame. The resting state is the default.
    struct Moment {
        /// 0...1 across the glass, nil when no light is sweeping.
        var shine: Double? = nil
        /// 0...1, the colour glowing out of the bead.
        var bloom: Double = 0
        /// The bead's scale.
        var pop: Double = 1
        /// The colour it comes from, and how far it has gone to the new one.
        var from: Tone? = nil, mix: Double = 1
    }

    /// Draws into a context whose origin is the top left (y down).
    func draw(_ g: CGContext, _ size: CGSize, _ m: Moment = Moment()) {
        let W = size.width, H = size.height, all = CGRect(origin: .zero, size: size)
        // A slim strip: the bead on the left, the words beside it. A squarer window (iOS may not allow a slim one): the bead
        // at the top left and the words below it, large, so the space is used rather than left empty.
        let strip = W / H >= 2.4
        let u = strip ? min(H, W / 3) : min(W / 3.4, H * 0.6), pad = strip ? u * 0.17 : min(W * 0.075, H * 0.09), D = strip ? u * 0.62 : H * 0.34
        let c = strip ? CGPoint(x: pad + D / 2, y: H / 2) : CGPoint(x: pad + D / 2 + u * 0.06, y: pad + D / 2 + u * 0.06)
        let col = Glass.mix(m.from ?? tone, tone, m.mix)
        let space = CGColorSpaceCreateDeviceRGB()
        func rgba(_ r: CGFloat, _ gg: CGFloat, _ b: CGFloat, _ a: CGFloat) -> CGColor { CGColor(colorSpace: space, components: [r, gg, b, a])! }
        func tint(_ a: CGFloat, lift: CGFloat = 0) -> CGColor { rgba(min(col.r + lift, 1), min(col.g + lift, 1), min(col.b + lift, 1), a) }
        func linear(_ cs: [CGColor], _ at: [CGFloat], _ from: CGPoint, _ to: CGPoint) {
            g.drawLinearGradient(CGGradient(colorsSpace: space, colors: cs as CFArray, locations: at)!, start: from, end: to, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        }
        func radial(_ cs: [CGColor], _ at: [CGFloat], _ p: CGPoint, _ r: CGFloat) {
            g.drawRadialGradient(CGGradient(colorsSpace: space, colors: cs as CFArray, locations: at)!, startCenter: p, startRadius: 0, endCenter: p, endRadius: r, options: [])
        }
        // How coloured it is, 0...1, changing smoothly with the colour itself: no jump at the start or end of a change.
        let was = m.from ?? tone, lit = CGFloat(tone != .idle ? (was == .idle ? m.mix : 1) : (was != .idle ? 1 - m.mix : 0))

        // Smoked glass: lighter at the top, deeper below.
        linear([rgba(0.170, 0.180, 0.212, 1), rgba(0.072, 0.077, 0.094, 1)], [0, 1], CGPoint(x: 0, y: 0), CGPoint(x: 0, y: H))
        // The state's colour, washed faintly through the glass from the bead, stronger while it blooms.
        let wash = 0.05 + 0.11 * lit + 0.30 * m.bloom
        radial([tint(wash), tint(wash * 0.35), tint(0)], [0, 0.45, 1], c, W * 0.85)
        // Light from the top left.
        radial([rgba(1, 1, 1, 0.10), rgba(1, 1, 1, 0)], [0, 1], CGPoint(x: W * 0.16, y: -H * 0.7), max(W, H) * 0.95)
        // Frost: a fixed fine grain, so the surface reads as material rather than flat paint.
        if let n = Glass.noise { g.saveGState(); g.setAlpha(0.05); g.setBlendMode(.overlay); g.draw(n, in: CGRect(x: 0, y: 0, width: CGFloat(n.width), height: CGFloat(n.height)), byTiling: true); g.restoreGState() }
        // A bright top edge (light catching the glass) and a dark one below.
        let edge = max(1, u * 0.018)
        g.saveGState(); g.clip(to: CGRect(x: 0, y: 0, width: W, height: edge))
        linear([rgba(1, 1, 1, 0.34), rgba(1, 1, 1, 0.10), rgba(1, 1, 1, 0.04)], [0, 0.55, 1], CGPoint(x: 0, y: 0), CGPoint(x: W, y: 0)); g.restoreGState()
        g.setFillColor(rgba(0, 0, 0, 0.45)); g.fill(CGRect(x: 0, y: H - edge, width: W, height: edge))

        // The sweep of light: a soft band with a bright core, at a slant, across the whole glass.
        if let s = m.shine {
            g.saveGState(); g.clip(to: all); g.setBlendMode(.plusLighter)
            let band = W * 0.22, x = -band * 1.5 + CGFloat(s) * (W + band * 3)
            g.translateBy(x: x, y: H / 2); g.rotate(by: 0.42)
            g.clip(to: CGRect(x: -band, y: -W, width: band * 2, height: W * 2))
            linear([rgba(1, 1, 1, 0), rgba(1, 1, 1, 0.10), rgba(1, 1, 1, 0.30), rgba(1, 1, 1, 0.10), rgba(1, 1, 1, 0)], [0, 0.32, 0.5, 0.68, 1], CGPoint(x: -band, y: 0), CGPoint(x: band, y: 0))
            g.restoreGState()
        }

        // The bead: glow, shadow, coloured glass, gloss, rim, symbol, and the progress ring round it.
        g.saveGState()
        g.translateBy(x: c.x, y: c.y); g.scaleBy(x: CGFloat(m.pop), y: CGFloat(m.pop)); g.translateBy(x: -c.x, y: -c.y)
        if m.bloom > 0.01 { radial([tint(0.55 * m.bloom), tint(0.18 * m.bloom), tint(0)], [0, 0.5, 1], c, D * 1.35) }
        let bead = CGRect(x: c.x - D / 2, y: c.y - D / 2, width: D, height: D)
        g.saveGState(); g.setShadow(offset: CGSize(width: 0, height: u * 0.035), blur: u * 0.10, color: rgba(0, 0, 0, 0.55))
        g.setFillColor(rgba(0.09, 0.10, 0.12, 1)); g.fillEllipse(in: bead); g.restoreGState()
        g.saveGState(); g.addEllipse(in: bead); g.clip()
        linear([rgba(1, 1, 1, 0.20), rgba(1, 1, 1, 0.07)], [0, 1], CGPoint(x: 0, y: bead.minY), CGPoint(x: 0, y: bead.maxY))
        if lit > 0.001 {
            g.saveGState(); g.setAlpha(lit); g.beginTransparencyLayer(auxiliaryInfo: nil)
            linear([tint(1, lift: 0.16), tint(1), tint(1, lift: -0.30)], [0, 0.5, 1], CGPoint(x: bead.minX, y: bead.minY), CGPoint(x: bead.maxX, y: bead.maxY))
            g.endTransparencyLayer(); g.restoreGState()
        }
        // Gloss across the top half, like light on a glass bead.
        let gloss = CGRect(x: bead.minX + D * 0.12, y: bead.minY + D * 0.04, width: D * 0.76, height: D * 0.5)
        g.addEllipse(in: gloss); g.clip()
        linear([rgba(1, 1, 1, 0.26 + 0.16 * lit), rgba(1, 1, 1, 0)], [0, 1], CGPoint(x: 0, y: gloss.minY), CGPoint(x: 0, y: gloss.maxY))
        g.restoreGState()
        g.setStrokeColor(rgba(1, 1, 1, 0.18 + 0.12 * lit)); g.setLineWidth(max(1, u * 0.012)); g.strokeEllipse(in: bead.insetBy(dx: u * 0.006, dy: u * 0.006))
        if let img = Glass.symbol(symbol, D * 0.42) {
            let s = min(D * 0.46 / CGFloat(img.width), D * 0.46 / CGFloat(img.height)), w = CGFloat(img.width) * s, h = CGFloat(img.height) * s
            g.saveGState(); g.translateBy(x: c.x - w / 2, y: c.y + h / 2); g.scaleBy(x: 1, y: -1)
            g.setShadow(offset: CGSize(width: 0, height: -u * 0.01), blur: u * 0.03, color: rgba(0, 0, 0, 0.35))
            g.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h)); g.restoreGState()
        }
        g.restoreGState()
        if let p = progress {
            let r = D / 2 + u * 0.06, lw = u * 0.05
            g.setLineCap(.round); g.setLineWidth(lw)
            g.setStrokeColor(rgba(1, 1, 1, 0.12)); g.addArc(center: c, radius: r, startAngle: 0, endAngle: .pi * 2, clockwise: false); g.strokePath()
            let e = -CGFloat.pi / 2 + CGFloat.pi * 2 * CGFloat(min(max(p, 0.02), 1))
            g.setStrokeColor(tint(1, lift: 0.08)); g.addArc(center: c, radius: r, startAngle: -.pi / 2, endAngle: e, clockwise: false); g.strokePath()
        }

        // Title and detail, one line each, cut short with an ellipsis when they don't fit.
        let tx = strip ? pad + D + u * 0.20 : pad, tw = W - tx - pad
        let tf = Glass.font(strip ? u * 0.25 : H * 0.13, bold: true), df = Glass.font(strip ? u * 0.19 : H * 0.1, bold: false)
        let tl = Glass.line(title, tf, rgba(1, 1, 1, 0.97), tw), dl = detail.isEmpty ? nil : Glass.line(detail, df, rgba(1, 1, 1, 0.64), tw)
        let ta = CTFontGetAscent(tf), td = CTFontGetDescent(tf), da = CTFontGetAscent(df), dd = CTFontGetDescent(df), gap = u * 0.035
        // Squarer: the words at the bottom, never up into the bead's ring.
        let block = ta + td + (dl == nil ? 0 : gap + da + dd), top = strip ? H / 2 - block / 2 : max(H - pad - block, c.y + D / 2 + u * 0.12)
        func put(_ l: CTLine, _ y: CGFloat) { g.saveGState(); g.textMatrix = .identity; g.translateBy(x: tx, y: y); g.scaleBy(x: 1, y: -1); CTLineDraw(l, g); g.restoreGState() }
        put(tl, top + ta)
        if let dl { put(dl, top + ta + td + gap + da) }
    }

    /// The colour part way from one state to the next.
    static func mix(_ a: Tone, _ b: Tone, _ t: Double) -> (r: CGFloat, g: CGFloat, b: CGFloat) {
        let k = CGFloat(min(max(t, 0), 1)), x = a.rgb, y = b.rgb
        return (x.r + (y.r - x.r) * k, x.g + (y.g - x.g) * k, x.b + (y.b - x.b) * k)
    }
    static func line(_ s: String, _ f: CTFont, _ color: CGColor, _ width: CGFloat) -> CTLine {
        let at: [NSAttributedString.Key: Any] = [NSAttributedString.Key(kCTFontAttributeName as String): f, NSAttributedString.Key(kCTForegroundColorAttributeName as String): color]
        let l = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: at))
        guard CGFloat(CTLineGetTypographicBounds(l, nil, nil, nil)) > width else { return l }
        return CTLineCreateTruncatedLine(l, Double(width), .end, CTLineCreateWithAttributedString(NSAttributedString(string: "…", attributes: at))) ?? l
    }
    static func font(_ size: CGFloat, bold: Bool) -> CTFont {
        #if canImport(UIKit)
        UIFont.systemFont(ofSize: size, weight: bold ? .semibold : .regular) as CTFont
        #else
        NSFont.systemFont(ofSize: size, weight: bold ? .semibold : .regular) as CTFont
        #endif
    }
    private static var symbols: [String: CGImage] = [:]
    /// An SF Symbol in white, as an image this many pixels tall (about).
    static func symbol(_ name: String, _ px: CGFloat) -> CGImage? {
        let key = "\(name)@\(Int(px))"; if let i = symbols[key] { return i }
        #if canImport(UIKit)
        let cfg = UIImage.SymbolConfiguration(pointSize: px, weight: .semibold)
        guard let img = UIImage(systemName: name, withConfiguration: cfg) ?? UIImage(systemName: "doc.on.clipboard", withConfiguration: cfg) else { return nil }
        let f = UIGraphicsImageRendererFormat(); f.scale = 1; f.opaque = false
        let out = UIGraphicsImageRenderer(size: img.size, format: f).image { _ in img.withTintColor(.white, renderingMode: .alwaysOriginal).draw(at: .zero) }.cgImage
        #else
        let cfg = NSImage.SymbolConfiguration(pointSize: px, weight: .semibold).applying(.init(paletteColors: [.white]))
        guard let img = (NSImage(systemSymbolName: name, accessibilityDescription: nil) ?? NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: nil))?.withSymbolConfiguration(cfg) else { return nil }
        var r = CGRect(origin: .zero, size: img.size); let out = img.cgImage(forProposedRect: &r, context: nil, hints: nil)
        #endif
        if symbols.count > 40 { symbols = [:] }
        symbols[key] = out; return out
    }
    /// A fixed fine grain (the same every run, so it never flickers).
    private static let noise: CGImage? = {
        let n = 96; var px = [UInt8](repeating: 0, count: n * n); var s: UInt32 = 0x9E3779B9
        for i in 0..<px.count { s = s &* 1664525 &+ 1013904223; px[i] = UInt8(truncatingIfNeeded: s >> 24) }
        guard let p = CGDataProvider(data: Data(px) as CFData) else { return nil }
        return CGImage(width: n, height: n, bitsPerComponent: 8, bitsPerPixel: 8, bytesPerRow: n, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGBitmapInfo(rawValue: 0), provider: p, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }()
}
