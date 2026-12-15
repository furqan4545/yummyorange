// Color Touch: the parts of the page that aren't the light. The keys along the bottom, your colors, and how it works.
//
// Based on nocamera by Cody Collier (https://github.com/os6/nocamera), MIT License, Copyright (c) 2026 Cody Collier.
import AppKit

/// A key along the bottom (or anywhere): clicking it does what pressing the key does.
final class CTKeyButton: NSButton {
    var run: () -> Void = {}
    @objc func go() { run() }
    convenience init(run: @escaping () -> Void) {
        self.init(title: "", target: nil, action: nil)
        isBordered = false; refusesFirstResponder = true
        target = self; action = #selector(go); self.run = run
    }
    override func resetCursorRects() { addCursorRect(bounds, cursor: .pointingHand) }
}

/// Your colors: the most recent ones as cards, as many as fit the screen.
final class CTDeckView: NSView {
    var picks: () -> [CTPick] = { [] }
    var format: () -> Int = { 0 }
    var onCopy: () -> Void = {}
    var sel = 0
    var cardsShown = 7
    private let cw: CGFloat = 200, ch: CGFloat = 220, gap: CGFloat = 28

    var shown: [CTPick] { Array(picks().suffix(cardsShown)) }
    /// Where card i is drawn (the selected one lifted), so clicks and the pointer match what you see.
    private func cardRect(_ i: Int, of n: Int) -> NSRect {
        let x0 = bounds.midX - (CGFloat(n) * (cw + gap) - gap) / 2, y0 = bounds.midY - 110
        return NSRect(x: x0 + CGFloat(i) * (cw + gap), y: y0 + (i == sel ? 14 : 0), width: cw, height: ch + 74)
    }

    override func draw(_ r: NSRect) {
        NSColor.white.setFill(); bounds.fill()
        let shown = self.shown, fmt = format()
        for (i, p) in shown.enumerated() {
            let card = cardRect(i, of: shown.count)
            let sh = NSShadow(); sh.shadowBlurRadius = 30; sh.shadowOffset = NSSize(width: 0, height: -10)
            sh.shadowColor = NSColor(white: 0, alpha: i == sel ? 0.18 : 0.1)
            NSGraphicsContext.saveGraphicsState(); sh.set(); NSColor.white.setFill()
            NSBezierPath(roundedRect: card, xRadius: 14, yRadius: 14).fill()
            NSGraphicsContext.restoreGraphicsState()
            NSGraphicsContext.saveGraphicsState()
            NSBezierPath(roundedRect: card, xRadius: 14, yRadius: 14).addClip()
            CTColor.ns(p.c).setFill(); NSRect(x: card.minX, y: card.maxY - ch, width: cw, height: ch).fill()
            NSGraphicsContext.restoreGraphicsState()
            func t(_ s: String, _ y: CGFloat, _ f: NSFont, _ g: CGFloat) {
                NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: NSColor(white: g, alpha: 1)])
                    .draw(at: NSPoint(x: card.minX + 14, y: card.minY + y))
            }
            t(CTColor.formats[fmt](p.c), 40, fmt == 0 ? .systemFont(ofSize: 17, weight: .semibold) : .monospacedDigitSystemFont(ofSize: 11.5, weight: .medium), 0.07)
            t(String(format: "%04d", p.n) + (p.screen == true ? "  ·  screen" : ""), 12, .monospacedDigitSystemFont(ofSize: 11, weight: .regular), 0.4)
        }
        let all = picks()
        let s = all.isEmpty ? "No colors yet. Press esc and hold something against the top of the screen."
            : "\(all.count) color\(all.count == 1 ? "" : "s")" + (all.count > shown.count ? ", the last \(shown.count) shown" : "")
        let a = NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: 15, weight: .medium), .foregroundColor: NSColor(white: 0.3, alpha: 1)])
        a.draw(at: NSPoint(x: bounds.midX - a.size().width / 2, y: all.isEmpty ? bounds.midY : 120))
        if !all.isEmpty {
            let g = NSAttributedString(string: "Click or ← → to choose   ·   return copies   ·   delete removes   ·   esc goes back",
                                       attributes: [.font: NSFont.systemFont(ofSize: 13), .foregroundColor: NSColor(white: 0.4, alpha: 1)])
            g.draw(at: NSPoint(x: bounds.midX - g.size().width / 2, y: 92))
        }
    }

    override func mouseDown(with e: NSEvent) {
        let pt = convert(e.locationInWindow, from: nil), n = shown.count
        guard let i = (0..<n).first(where: { cardRect($0, of: n).contains(pt) }) else { return }
        sel = i; needsDisplay = true; window?.invalidateCursorRects(for: self)
        if e.clickCount == 2 { onCopy() }
    }
    override func resetCursorRects() { let n = shown.count; for i in 0..<n { addCursorRect(cardRect(i, of: n), cursor: .pointingHand) } }
}

/// How it works: a thin line from the notch to the sensor's live readings, then three tiles showing the path of the
/// light: white light from the screen, the color that bounces back (your last one), and what the sensor read.
final class CTHowView: NSView {
    private let live = NSTextField(labelWithString: ""), colorTile = NSView(), readTile = NSTextField(labelWithString: "")
    var onBack: () -> Void = {}

    init(frame: NSRect, notchDepth: CGFloat) {
        super.init(frame: frame)
        wantsLayer = true; layer?.backgroundColor = NSColor.white.cgColor
        // Laid out for a screen 982 points tall; a shorter one (1024 × 640, 1024 × 665) shows it all, a little smaller.
        let scale = min(1, frame.height / 982)
        let content = NSView(frame: bounds)
        content.setBoundsSize(NSSize(width: frame.width / scale, height: frame.height / scale))
        content.autoresizingMask = [.width, .height]
        addSubview(content)
        let W = frame.width / scale, H = frame.height / scale, ink = NSColor(white: 0.07, alpha: 1), soft = NSColor(white: 0.4, alpha: 1)
        func y(_ top: CGFloat, _ h: CGFloat) -> CGFloat { H - (H / 2 + top - 491) - h }    // laid out for 982 points tall, centered
        @discardableResult
        func label(_ s: String, _ f: NSFont, _ c: NSColor, _ r: NSRect, _ align: NSTextAlignment = .left, kern: CGFloat = 0, lh: CGFloat = 1) -> NSTextField {
            let p = NSMutableParagraphStyle(); p.alignment = align; p.lineHeightMultiple = lh
            let t = NSTextField(labelWithString: ""); t.maximumNumberOfLines = 0; t.lineBreakMode = .byWordWrapping
            t.attributedStringValue = NSAttributedString(string: s, attributes: [.font: f, .foregroundColor: c, .kern: kern, .paragraphStyle: p])
            t.frame = r; content.addSubview(t); return t
        }
        // the label, hanging from the notch
        let top = H - max(notchDepth / scale, 24)
        let line = NSView(frame: NSRect(x: W / 2 - 0.5, y: top - 64, width: 1, height: 56)); line.wantsLayer = true
        line.layer?.backgroundColor = NSColor(white: 0, alpha: 0.28).cgColor; content.addSubview(line)
        label("Light sensor, beside the camera", .systemFont(ofSize: 13, weight: .medium), ink, NSRect(x: 0, y: top - 92, width: W, height: 18), .center)
        live.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular); live.textColor = soft; live.alignment = .center
        live.frame = NSRect(x: 0, y: top - 112, width: W, height: 16); content.addSubview(live)
        // the title and the three tiles
        label("How it sees color", .systemFont(ofSize: 30, weight: .semibold), ink, NSRect(x: 0, y: y(262, 38), width: W, height: 38), .center, kern: -0.5)
        let T: CGFloat = 192, gap: CGFloat = 64, x0 = W / 2 - (3 * T + 2 * gap) / 2, ty = y(340, T)
        let caps = ["The screen shines white light on it.", "It bounces back its own color.", "The sensor beside the camera reads that light."]
        for i in 0..<3 {
            let x = x0 + CGFloat(i) * (T + gap)
            let tile = i == 1 ? colorTile : NSView()
            tile.frame = NSRect(x: x, y: ty, width: T, height: T); tile.wantsLayer = true
            let l = tile.layer!; l.cornerRadius = 18; l.masksToBounds = false
            switch i {
            case 0:  // white light: a warm glow around a white tile
                l.backgroundColor = NSColor.white.cgColor; l.borderWidth = 1; l.borderColor = NSColor(white: 0, alpha: 0.08).cgColor
                l.shadowColor = NSColor(srgbRed: 1, green: 0.93, blue: 0.78, alpha: 1).cgColor; l.shadowOpacity = 1; l.shadowRadius = 34; l.shadowOffset = .zero
            case 1:
                l.shadowOpacity = 0.28; l.shadowRadius = 22; l.shadowOffset = CGSize(width: 0, height: -14)
            default:
                l.backgroundColor = NSColor(white: 0.957, alpha: 1).cgColor
            }
            content.addSubview(tile)
            label(caps[i], .systemFont(ofSize: 15), ink, NSRect(x: x, y: ty - 64, width: T, height: 44), lh: 1.15)
            if i < 2, let arrow = NSImage(systemSymbolName: "arrow.right", accessibilityDescription: nil) {
                let iv = NSImageView(image: arrow)
                iv.symbolConfiguration = .init(pointSize: 17, weight: .light); iv.contentTintColor = NSColor(white: 0.55, alpha: 1)
                iv.frame = NSRect(x: x + T, y: ty + T / 2 - 12, width: gap, height: 24); content.addSubview(iv)
            }
        }
        readTile.maximumNumberOfLines = 3
        readTile.frame = NSRect(x: x0 + 2 * (T + gap) + 26, y: ty + T / 2 - 44, width: T - 40, height: 88); content.addSubview(readTile)
        label("The screen blinks black once to measure the room's own light, which is then taken away. A phone screen makes its own light, so for screens it reads that light instead. It's the sensor macOS uses for True Tone. The camera stays off.",
              .systemFont(ofSize: 14), soft, NSRect(x: W / 2 - 280, y: y(690, 62), width: 560, height: 62), .center, lh: 1.25)
        // the way back: a pill-shaped button right under the text
        let back = NSMutableAttributedString(string: "esc   ", attributes: [.font: NSFont.monospacedSystemFont(ofSize: 13, weight: .semibold), .foregroundColor: ink])
        back.append(NSAttributedString(string: "Back to measuring", attributes: [.font: NSFont.systemFont(ofSize: 15, weight: .medium), .foregroundColor: ink]))
        let b = CTKeyButton { [weak self] in self?.onBack() }
        b.attributedTitle = back
        let bw = b.fittingSize.width + 44
        b.frame = NSRect(x: W / 2 - bw / 2, y: y(770, 40), width: bw, height: 40)
        b.wantsLayer = true; b.layer?.cornerRadius = 20; b.layer?.borderWidth = 1
        b.layer?.borderColor = NSColor(white: 0, alpha: 0.16).cgColor; b.layer?.backgroundColor = NSColor(white: 0.97, alpha: 1).cgColor
        content.addSubview(b)
        // credit, as the MIT license asks
        label("Color reading based on nocamera by Cody Collier (MIT License).", .systemFont(ofSize: 11), NSColor(white: 0.45, alpha: 1),
              NSRect(x: 0, y: 34, width: W, height: 16), .center)
    }
    required init?(coder: NSCoder) { fatalError("not used") }

    /// Before it opens: your last color and what the sensor read for it (a red hat's numbers until you've measured one).
    func refresh(last: CTV3?, bounce: CTV3?) {
        let pair = last.flatMap { c in bounce.map { (c, $0) } }
        let c = pair?.0 ?? (0.867, 0.239, 0.302), r = pair?.1 ?? (57.2, 33.0, 13.2)
        colorTile.layer?.backgroundColor = CTColor.ns(c).cgColor; colorTile.layer?.shadowColor = CTColor.ns(c).cgColor
        let p = NSMutableParagraphStyle(); p.lineHeightMultiple = 1.5
        readTile.attributedStringValue = NSAttributedString(string: String(format: "X   %.1f\nY   %.1f\nZ   %.1f", r.0, r.1, r.2),
            attributes: [.font: NSFont.monospacedDigitSystemFont(ofSize: 17, weight: .medium), .foregroundColor: NSColor(white: 0.2, alpha: 1), .paragraphStyle: p])
    }
    /// The live line: what the sensor reads right now, and the color temperature of the room's light.
    func update(_ v: CTV3) {
        let k = CTColor.kelvin(v).map { String(format: "   ·   %.0f K", $0) } ?? ""
        live.stringValue = String(format: "X %.1f   Y %.1f   Z %.1f", v.0, v.1, v.2) + k
    }
    override func mouseDown(with e: NSEvent) { onBack() }
}
