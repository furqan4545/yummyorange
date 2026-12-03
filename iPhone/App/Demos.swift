import SwiftUI

// Moving pictures for the guide: each one loops by itself like a GIF, but is drawn live (sharp at any size, light and dark).
// Every value is worked out from the time in the loop, so a demo always plays the same way. Reduce Motion: it holds still
// on the moment that explains it best.

/// Plays a looping demo: `t` runs from 0 to `length` seconds, again and again. Reduce Motion: holds still at `rest`.
struct Loop<Content: View>: View {
    let length: Double, rest: Double
    /// Held at this moment instead of playing (the storyboard used to check a demo frame by frame).
    var at: Double? = nil
    @ViewBuilder let content: (Double) -> Content
    @Environment(\.accessibilityReduceMotion) private var calm
    @State private var start = Date()
    var body: some View {
        if let at { content(at) } else if calm { content(rest) } else {
            TimelineView(.animation) { ctx in content(max(0, ctx.date.timeIntervalSince(start)).truncatingRemainder(dividingBy: length)) }
        }
    }
}

enum Ease {
    static func clamp(_ x: Double) -> Double { min(1, max(0, x)) }
    /// 0 before `a`, 1 after `b`, smooth in between.
    static func step(_ t: Double, _ a: Double, _ b: Double) -> Double { let x = clamp((t - a) / (b - a)); return x * x * (3 - 2 * x) }
    /// Rises over a...b, holds, falls over c...d.
    static func pulse(_ t: Double, _ a: Double, _ b: Double, _ c: Double, _ d: Double) -> Double { step(t, a, b) * (1 - step(t, c, d)) }
    /// A critically damped spring from 0 to 1, starting at `a` (no overshoot).
    static func settle(_ t: Double, _ a: Double, response: Double = 0.32) -> Double {
        guard t > a else { return 0 }
        let w = 2 * Double.pi / response, x = (t - a) * w
        return 1 - (1 + x) * exp(-x)
    }
    static func mix(_ a: CGFloat, _ b: CGFloat, _ x: Double) -> CGFloat { a + (b - a) * CGFloat(x) }
    static func mix(_ a: CGPoint, _ b: CGPoint, _ x: Double) -> CGPoint { CGPoint(x: mix(a.x, b.x, x), y: mix(a.y, b.y, x)) }
}

/// A fingertip, as Apple's own demos show a touch: a soft grey disc with a white ring. Pressed, it shrinks and darkens a little.
struct Finger: View {
    var pressed: Double
    var body: some View {
        Circle().fill(Color.black.opacity(0.2 + 0.16 * pressed))
            .overlay(Circle().stroke(Color.white.opacity(0.95), lineWidth: 2.5))
            .frame(width: 38, height: 38)
            .scaleEffect(1 - 0.16 * pressed)
            .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
            .allowsHitTesting(false)
    }
}

// MARK: - Allow Paste

/// The real Settings screens, with a finger: Paste from Other Apps, then Allow, and the tick moves to Allow.
/// `steps`: the two steps under it, the current one lit. `allowed`: done already, so it rests on Allow with nothing moving.
struct PasteWalkthrough: View {
    var steps = true
    var allowed = false
    var at: Double? = nil
    /// The screenshots' own size, in points, and where the taps land (measured when the pictures were taken).
    private static let size = CGSize(width: 440, height: 333.33)
    private static let pasteRow = CGRect(x: 20, y: 243.3, width: 400, height: 52), pasteTap = CGPoint(x: 128, y: 269)
    private static let allowRow = CGRect(x: 20, y: 239.7, width: 400, height: 53), allowTap = CGPoint(x: 64, y: 266)
    private static let length = 6.4

    var body: some View {
        Loop(length: Self.length, rest: 3.6, at: at) { t in
            let t = allowed ? 3.6 : t
            VStack(spacing: 18) {
                screens(t)
                if steps { stepList(t) }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(allowed ? "Paste from Other Apps is set to Allow." : "In Settings, tap Paste from Other Apps, then tap Allow.")
    }

    private func screens(_ t: Double) -> some View {
        // Seconds: finger in 0.2–0.5, to the row 0.5–1.1, press 1.1–1.35, the options slide in 1.35–1.8, finger to Allow
        // 1.95–2.6, press 2.6–2.85 (the tick moves), finger away 3.1–3.6, hold, back to the start 5.7–6.3.
        GeometryReader { g in
            let k = g.size.width / Self.size.width, w = g.size.width
            let push = Ease.step(t, 1.35, 1.8), picked = Ease.step(t, 2.72, 2.85), back = Ease.step(t, 5.7, 6.3)
            let press1 = Ease.pulse(t, 1.1, 1.18, 1.3, 1.4), press2 = Ease.pulse(t, 2.6, 2.68, 2.8, 2.9)
            ZStack(alignment: .topLeading) {
                Image("paste-1-app").resizable().frame(width: w, height: Self.size.height * k)
                    .overlay(alignment: .topLeading) { highlight(Self.pasteRow, k, press1) }
                    .offset(x: -w * 0.3 * push)
                    .opacity(push > 0.999 ? 0 : 1)
                ZStack(alignment: .topLeading) {
                    Image("paste-2-ask").resizable().frame(width: w, height: Self.size.height * k)
                    Image("paste-3-allow").resizable().frame(width: w, height: Self.size.height * k).opacity(picked)
                    highlight(Self.allowRow, k, press2)
                }
                .shadow(color: .black.opacity(push > 0 && push < 1 ? 0.18 : 0), radius: 10, x: -4)
                .offset(x: w * (1 - push))
                // Back to the start: the first screen fades in over everything, ready to loop.
                Image("paste-1-app").resizable().frame(width: w, height: Self.size.height * k).opacity(back)
                finger(t, k)
            }
        }
        .aspectRatio(Self.size.width / Self.size.height, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color(.separator), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
    }
    /// The grey a row turns while it's touched, as in Settings.
    private func highlight(_ r: CGRect, _ k: CGFloat, _ on: Double) -> some View {
        Rectangle().fill(Color.gray.opacity(0.28 * on))
            .frame(width: r.width * k, height: r.height * k).offset(x: r.minX * k, y: r.minY * k)
            .allowsHitTesting(false)
    }
    @ViewBuilder private func finger(_ t: Double, _ k: CGFloat) -> some View {
        let start = CGPoint(x: 330, y: 330), away = CGPoint(x: 300, y: 340)
        let p: CGPoint = t < 1.95 ? Ease.mix(start, Self.pasteTap, Ease.step(t, 0.5, 1.1))
            : t < 3.1 ? Ease.mix(Self.pasteTap, Self.allowTap, Ease.step(t, 1.95, 2.6))
            : Ease.mix(Self.allowTap, away, Ease.step(t, 3.1, 3.6))
        let pressed = max(Ease.pulse(t, 1.1, 1.18, 1.3, 1.4), Ease.pulse(t, 2.6, 2.68, 2.8, 2.9))
        let seen = Ease.step(t, 0.2, 0.5) * (1 - Ease.step(t, 3.2, 3.6))
        Finger(pressed: pressed).position(x: p.x * k, y: p.y * k).opacity(seen)
    }
    private func stepList(_ t: Double) -> some View {
        let second = t >= 1.6 && t < 5.7
        return VStack(alignment: .leading, spacing: 12) {
            step(1, "Tap **Paste from Other Apps**", lit: !second)
            step(2, "Tap **Allow**", lit: second)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    private func step(_ n: Int, _ s: LocalizedStringKey, lit: Bool) -> some View {
        HStack(spacing: 12) {
            Text("\(n)").font(.subheadline.weight(.bold)).foregroundStyle(.white)
                .frame(width: 30, height: 30).background(lit ? Color("Brand") : Color(.tertiaryLabel), in: Circle())
            Text(s).font(.body).foregroundStyle(lit ? .primary : .secondary)
        }
        .animation(.easeOut(duration: 0.2), value: lit)
    }
}

/// Allow Paste, from Settings and the Guide: why, the moving picture, and the way there.
struct AllowPasteView: View {
    @ObservedObject var sync: Sync
    @Environment(\.scenePhase) private var phase
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Label(sync.allowed ? "Paste is allowed" : "Paste isn’t allowed yet", systemImage: sync.allowed ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                    .font(.headline).foregroundStyle(sync.allowed ? Color.okText : Color.alertText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("Lets what you copy in other apps go to your Mac without iPhone asking you every time.")
                    .font(.subheadline).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading)
                PasteWalkthrough(allowed: sync.allowed)
                if !sync.allowed {
                    Button { UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!) } label: {
                        Text("Open Settings").font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 52).background(Color("Brand"), in: Capsule())
                    }
                    .buttonStyle(Pressable())
                }
            }
            .padding(24)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Allow Paste").navigationBarTitleDisplayMode(.inline)
        // Back from Settings: one quick look tells whether paste is allowed now.
        .onChange(of: phase) { if $0 == .active { sync.probe() } }
    }
}

// MARK: - The chat's gestures

/// A small chat, the way the app draws it, for the gesture demos.
private struct MiniBubble: View {
    let text: String, mine: Bool
    var width: CGFloat? = nil
    var body: some View {
        Text(text).font(.subheadline).lineLimit(1)
            .foregroundStyle(mine ? Color.white : Color.primary)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .frame(width: width)
            .background(mine ? Color("Brand") : Color(.systemGray5), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .fixedSize()
    }
}
/// A photo for the demos: a sunset, drawn.
private struct MiniPhoto: View {
    var body: some View {
        LinearGradient(colors: [Color(red: 0.55, green: 0.5, blue: 0.82), Color(red: 0.96, green: 0.66, blue: 0.62), Color(red: 1, green: 0.86, blue: 0.62)], startPoint: .top, endPoint: .bottom)
            .overlay(alignment: .bottom) {
                ZStack(alignment: .bottom) {
                    Circle().fill(Color.white.opacity(0.75)).frame(width: 34).offset(x: 28, y: -46)
                    Triangle().fill(Color(red: 0.45, green: 0.36, blue: 0.6)).frame(width: 150, height: 62).offset(x: -40)
                    Triangle().fill(Color(red: 0.36, green: 0.29, blue: 0.5)).frame(width: 170, height: 48).offset(x: 46)
                }
            }
            .clipped()
    }
    private struct Triangle: Shape { func path(in r: CGRect) -> Path { Path { p in p.move(to: CGPoint(x: r.midX, y: r.minY)); p.addLine(to: CGPoint(x: r.maxX, y: r.maxY)); p.addLine(to: CGPoint(x: r.minX, y: r.maxY)); p.closeSubpath() } } }
}
/// The note the app shows after copying, small.
private struct MiniNote: View {
    let text: String, symbol: String
    var body: some View {
        HStack(spacing: 6) { Image(systemName: symbol).foregroundStyle(.green); Text(text) }
            .font(.footnote.weight(.semibold)).padding(.horizontal, 14).padding(.vertical, 8)
            .background(.regularMaterial, in: Capsule())
            .overlay(Capsule().stroke(Color(.separator).opacity(0.5), lineWidth: 0.5))
            .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
    }
}
/// The frame every chat demo sits in: a piece of the chat screen.
private struct DemoFrame<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        ZStack(alignment: .topLeading) { Color(.systemBackground); content }
            .frame(width: 300, height: 340)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color(.separator), lineWidth: 0.5))
            .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
    }
}

/// Swipe a bubble left and let go: copied. One of this iPhone's bubbles (on the right): it slides into the empty side, and
/// the copy sign comes in from the edge behind it, as in the chat.
struct SwipeCopyDemo: View {
    var at: Double? = nil
    /// The swiped bubble: 196 wide, its right edge at 288; the sign sits 10 past that edge (off the card until it's pulled).
    private static let edge: CGFloat = 288 + 10 + 20
    var body: some View {
        Loop(length: 4.4, rest: 1.5, at: at) { t in
            DemoFrame {
                let pull = t < 1.6 ? 82 * Ease.step(t, 0.6, 1.45) : 82 * (1 - Ease.settle(t, 1.6, response: 0.3))
                let shift = -(min(pull, 36) + max(0, pull - 36) * 0.45)
                let armed = pull >= 64 && t < 1.6, lifting = t >= 1.6 && t < 2.3
                let letGo = -(36 + (82 - 36) * 0.45)
                MiniBubble(text: "Gate B12 · Boarding 6:10", mine: false).position(x: 104, y: 84)
                MiniBubble(text: "The Wi-Fi is orange-42", mine: true, width: 196).position(x: 190 + shift, y: 150)
                CopySign(shown: min(1, pull / 64), on: armed || lifting, bounce: armed).position(x: Self.edge + shift, y: 150)
                    .opacity(t < 2.2 ? 1 : 0)
                if lifting { CopyPage(lift: Ease.clamp((t - 1.6) / 0.55)).position(x: Self.edge + letGo, y: 150) }
                MiniNote(text: "Copied · On Mac", symbol: "checkmark.circle.fill").position(x: 150, y: 300)
                    .opacity(Ease.pulse(t, 1.75, 1.95, 3.6, 3.9)).offset(y: 12 * (1 - Ease.step(t, 1.75, 2.0)))
                Finger(pressed: Ease.pulse(t, 0.45, 0.55, 1.55, 1.65)).position(x: 230 + shift, y: 150)
                    .opacity(Ease.step(t, 0.25, 0.45) * (1 - Ease.step(t, 1.6, 1.85)))
            }
        }
        .accessibilityElement(children: .ignore).accessibilityLabel("A bubble swiped to the left is copied.")
    }
}

/// Hold a bubble: Copy, Save to Photos, Delete.
struct HoldMenuDemo: View {
    var at: Double? = nil
    var body: some View {
        Loop(length: 4.8, rest: 1.9, at: at) { t in
            DemoFrame {
                let lift = Ease.pulse(t, 0.75, 1.15, 2.35, 2.6), menu = Ease.pulse(t, 1.15, 1.4, 2.35, 2.55)
                MiniBubble(text: "Landing at 6:40", mine: true).position(x: 222, y: 60).opacity(1 - 0.6 * lift)
                MiniPhoto().frame(width: 150, height: 112).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .scaleEffect(1 + 0.04 * lift).shadow(color: .black.opacity(0.25 * lift), radius: 14, y: 6)
                    .position(x: 206, y: 150)
                menuCard(t).scaleEffect(0.88 + 0.12 * menu, anchor: .topTrailing).opacity(menu).position(x: 200, y: 275)
                MiniNote(text: "Copied · On Mac", symbol: "checkmark.circle.fill").position(x: 150, y: 312)
                    .opacity(Ease.pulse(t, 2.55, 2.75, 4.1, 4.4))
                let p = t < 1.6 ? CGPoint(x: 200, y: 150) : Ease.mix(CGPoint(x: 200, y: 150), CGPoint(x: 140, y: 234), Ease.step(t, 1.6, 2.1))
                Finger(pressed: max(Ease.pulse(t, 0.6, 0.75, 1.3, 1.4), Ease.pulse(t, 2.1, 2.18, 2.28, 2.38))).position(p)
                    .opacity(Ease.step(t, 0.3, 0.5) * (1 - Ease.step(t, 2.4, 2.7)))
            }
        }
        .accessibilityElement(children: .ignore).accessibilityLabel("Holding a bubble shows Copy, Save to Photos and Delete.")
    }
    private func menuCard(_ t: Double) -> some View {
        let tap = Ease.pulse(t, 2.1, 2.18, 2.28, 2.38)
        return VStack(spacing: 0) {
            row("doc.on.doc", "Copy", .primary).background(Color.gray.opacity(0.22 * tap))
            Divider()
            row("square.and.arrow.down", "Save to Photos", .primary)
            Divider()
            row("trash", "Delete", .red)
        }
        .frame(width: 190)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.18), radius: 16, y: 6)
    }
    private func row(_ symbol: String, _ name: String, _ color: Color) -> some View {
        HStack(spacing: 10) { Image(systemName: symbol).frame(width: 20); Text(name); Spacer() }
            .font(.subheadline).foregroundStyle(color).padding(.horizontal, 14).frame(height: 40)
    }
}

/// Select, tick a few, Copy: all of them at once.
struct SelectDemo: View {
    var at: Double? = nil
    var body: some View {
        Loop(length: 5.4, rest: 2.7, at: at) { t in
            DemoFrame {
                let on = Ease.pulse(t, 0.85, 1.15, 3.45, 3.7)
                let tick1 = t >= 1.7 && t < 3.6, tick2 = t >= 2.3 && t < 3.6
                Text(on > 0.5 ? (tick2 ? "2 Selected" : tick1 ? "1 Selected" : "Select Items") : "").font(.subheadline.weight(.semibold)).position(x: 150, y: 26)
                Text(on > 0.5 ? "Done" : "Select").font(.subheadline.weight(on > 0.5 ? .semibold : .regular)).foregroundStyle(Color("BrandText")).position(x: 262, y: 26)
                circle(tick1, on).position(x: 22, y: 92)
                MiniBubble(text: "The Wi-Fi is orange-42", mine: false).position(x: 106 + 30 * on, y: 92)
                circle(false, on).position(x: 22, y: 148)
                MiniBubble(text: "Landing at 6:40", mine: true).position(x: 222, y: 148)
                circle(tick2, on).position(x: 22, y: 204)
                MiniBubble(text: "Gate B12", mine: false).position(x: 52 + 30 * on, y: 204)
                bottom(on, t).position(x: 150, y: 302)
                MiniNote(text: "2 Items Copied · On Mac", symbol: "checkmark.circle.fill").position(x: 150, y: 256)
                    .opacity(Ease.pulse(t, 3.55, 3.75, 4.9, 5.2))
                let p = finger(t)
                Finger(pressed: max(Ease.pulse(t, 0.65, 0.73, 0.82, 0.9), Ease.pulse(t, 1.55, 1.62, 1.7, 1.78), Ease.pulse(t, 2.15, 2.22, 2.3, 2.38), Ease.pulse(t, 3.1, 3.18, 3.28, 3.36)))
                    .position(p).opacity(Ease.step(t, 0.3, 0.5) * (1 - Ease.step(t, 3.4, 3.7)))
            }
        }
        .accessibilityElement(children: .ignore).accessibilityLabel("Tap Select, tick the bubbles, then tap Copy.")
    }
    private func finger(_ t: Double) -> CGPoint {
        let select = CGPoint(x: 262, y: 26), b1 = CGPoint(x: 120, y: 92), b3 = CGPoint(x: 82, y: 204), copy = CGPoint(x: 62, y: 302)
        if t < 1.2 { return Ease.mix(CGPoint(x: 230, y: 110), select, Ease.step(t, 0.35, 0.65)) }
        if t < 1.9 { return Ease.mix(select, b1, Ease.step(t, 1.2, 1.55)) }
        if t < 2.5 { return Ease.mix(b1, b3, Ease.step(t, 1.85, 2.15)) }
        return Ease.mix(b3, copy, Ease.step(t, 2.6, 3.1))
    }
    private func circle(_ ticked: Bool, _ on: Double) -> some View {
        Image(systemName: ticked ? "checkmark.circle.fill" : "circle").font(.system(size: 20))
            .foregroundStyle(ticked ? Color.white : Color(.tertiaryLabel), ticked ? Color("Brand") : Color(.tertiaryLabel))
            .symbolRenderingMode(.palette).opacity(on).offset(x: -18 * (1 - on))
    }
    private func bottom(_ on: Double, _ t: Double) -> some View {
        ZStack {
            HStack(spacing: 6) { Image(systemName: "photo.on.rectangle.angled"); Text("Photos & Videos") }
                .font(.subheadline.weight(.semibold)).foregroundStyle(.white)
                .frame(width: 264, height: 44).background(Color("Brand"), in: Capsule()).opacity(1 - on)
            HStack(spacing: 0) {
                tool("doc.on.doc", "Copy", .primary, Ease.pulse(t, 3.1, 3.18, 3.28, 3.36)); tool("square.and.arrow.down", "Save", .primary, 0); tool("trash", "Delete", .red, 0)
            }
            .frame(width: 264, height: 44).background(.regularMaterial, in: Capsule()).overlay(Capsule().stroke(Color(.separator).opacity(0.5), lineWidth: 0.5))
            .opacity(on)
        }
    }
    private func tool(_ symbol: String, _ name: String, _ color: Color, _ press: Double) -> some View {
        VStack(spacing: 1) { Image(systemName: symbol).font(.system(size: 14, weight: .medium)); Text(name).font(.system(size: 9, weight: .semibold)) }
            .foregroundStyle(color).frame(maxWidth: .infinity).scaleEffect(1 - 0.08 * press)
    }
}

/// Tap a photo to open it; swipe down to close it. The chat stays put underneath, as it does in the app.
struct OpenCloseDemo: View {
    var at: Double? = nil
    var body: some View {
        Loop(length: 4.6, rest: 1.5, at: at) { t in
            DemoFrame {
                MiniBubble(text: "Landing at 6:40", mine: true).position(x: 222, y: 60)
                MiniPhoto().frame(width: 150, height: 112).clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous)).position(x: 206, y: 150)
                let open = Ease.step(t, 0.85, 1.25), pull = 120 * Ease.step(t, 1.75, 2.4), gone = Ease.step(t, 2.45, 2.75)
                Color.black.opacity(0.94 * open * (1 - gone) * (1 - 0.45 * pull / 120)).frame(width: 300, height: 340)
                MiniPhoto()
                    .frame(width: Ease.mix(150, 300, open), height: Ease.mix(112, 225, open))
                    .clipShape(RoundedRectangle(cornerRadius: Ease.mix(18, 4, open), style: .continuous))
                    .scaleEffect(1 - 0.15 * pull / 120 - 0.1 * gone)
                    .position(x: Ease.mix(206, 150, open), y: Ease.mix(150, 170, open) + pull + 200 * gone)
                    .opacity(open > 0 ? 1 - gone : 0)
                let a = Ease.step(t, 0.3, 0.45) * (1 - Ease.step(t, 0.9, 1.05)), b = Ease.step(t, 1.4, 1.55) * (1 - Ease.step(t, 2.45, 2.6))
                Finger(pressed: max(Ease.pulse(t, 0.6, 0.68, 0.78, 0.86), Ease.pulse(t, 1.6, 1.7, 2.38, 2.46)))
                    .position(t < 1.2 ? CGPoint(x: 200, y: 150) : CGPoint(x: 150, y: 150 + pull)).opacity(max(a, b))
            }
        }
        .accessibilityElement(children: .ignore).accessibilityLabel("Tap a photo to open it, then swipe down to close it.")
    }
}

/// Tests only (launch argument -demoStoryboard <name>): one demo drawn at fixed moments, side by side, to check every step.
struct DemoStoryboard: View {
    let name: String
    private var moments: [Double] {
        switch name { case "paste": stride(from: 0.0, to: 6.4, by: 0.4).map { $0 }; case "select": stride(from: 0.0, to: 5.4, by: 0.36).map { $0 }; default: stride(from: 0.0, to: 4.8, by: 0.3).map { $0 } }
    }
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(name == "paste" ? 136 : 104), spacing: 6), count: name == "paste" ? 3 : 4), spacing: 8) {
            ForEach(moments, id: \.self) { t in
                VStack(spacing: 2) {
                    frame(t).frame(width: name == "paste" ? 136 : 104, height: name == "paste" ? 103 : 118)
                    Text(String(format: "%.2f s", t)).font(.system(size: 9)).foregroundStyle(.secondary)
                }
            }
        }
        .padding(.top, 54)
        .frame(maxHeight: .infinity, alignment: .top)
    }
    @ViewBuilder private func frame(_ t: Double) -> some View {
        switch name {
        case "paste": PasteWalkthrough(steps: false, at: t).frame(width: 440, height: 333.33).scaleEffect(136 / 440).frame(width: 136, height: 103)
        case "hold": HoldMenuDemo(at: t).scaleEffect(104 / 300).frame(width: 104, height: 118)
        case "select": SelectDemo(at: t).scaleEffect(104 / 300).frame(width: 104, height: 118)
        case "open": OpenCloseDemo(at: t).scaleEffect(104 / 300).frame(width: 104, height: 118)
        default: SwipeCopyDemo(at: t).scaleEffect(104 / 300).frame(width: 104, height: 118)
        }
    }
}
