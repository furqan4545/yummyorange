import SwiftUI

/// A moving picture a guide card plays instead of a screenshot.
enum Demo { case paste, swipe, hold, select, open }

/// The ways to send and to use the chat, each with a real screenshot or a moving picture: in the empty chat, and the Guide.
struct Tip: Identifiable {
    let id: String, title: String, line: String, steps: [String]
    var demo: Demo? = nil
    var image: String { "guide-\(id)" }
    var symbol: String {
        switch demo { case .paste: "doc.on.clipboard"; case .swipe: "hand.draw"; case .hold: "hand.tap"; case .select: "checkmark.circle"; case .open: "arrow.up.left.and.arrow.down.right"; case nil: "photo" }
    }
    static func named(_ id: String) -> Tip { all.first { $0.id == id }! }
    /// The Guide's sections, in order.
    static let sections: [(title: String, ids: [String])] = [
        ("Set Up", ["paste", "window"]), ("In the Chat", ["swipe", "hold", "select", "open"]),
        ("Send from iPhone", ["text", "copy", "video", "many"]), ("From Your Mac", ["mac"]),
    ]
    static let all: [Tip] = [
        Tip(id: "paste", title: "Allow Paste", line: "So iPhone doesn’t ask each time", steps: ["Tap Open Settings", "Tap Paste from Other Apps", "Tap Allow"], demo: .paste),
        Tip(id: "swipe", title: "Copy from the Chat", line: "Swipe a bubble left", steps: ["Swipe a bubble to the left", "Let go: it’s on this iPhone and your Mac"], demo: .swipe),
        Tip(id: "hold", title: "More for a Bubble", line: "Hold it: Copy, Save, Delete", steps: ["Touch and hold a bubble", "Tap Copy, Save to Photos or Delete"], demo: .hold),
        Tip(id: "select", title: "Copy Several", line: "Select, tick them, Copy", steps: ["Tap Select", "Tick the bubbles you want", "Tap Copy"], demo: .select),
        Tip(id: "open", title: "Open and Close", line: "Tap to open, swipe down to close", steps: ["Tap a photo or video to open it", "Swipe down to close it"], demo: .open),
        Tip(id: "text", title: "Text", line: "Copy anything. It’s on your Mac.", steps: ["Select text in any app", "Tap Copy"]),
        Tip(id: "copy", title: "Photos", line: "Share › Copy Photo", steps: ["Open the photo, tap Share", "Tap Copy Photo"]),
        Tip(id: "video", title: "Videos", line: "Share › YummyOrange", steps: ["Open the video, tap Share", "Tap YummyOrange"]),
        Tip(id: "many", title: "Many at Once", line: "The Photos & Videos button", steps: ["Tap Photos & Videos here", "Pick them, tap Add"]),
        Tip(id: "mac", title: "From Your Mac", line: "⌘C on the Mac. It’s here.", steps: ["Copy on your Mac with ⌘C", "Paste here, or find it in the chat"]),
        Tip(id: "window", title: "Floating Window", line: "Keep it open", steps: ["Leave the app: the window comes along", "Slide it to the edge to tuck it away"]),
    ]
    /// The four the empty chat shows.
    static let first = all.filter { ["text", "copy", "video", "mac"].contains($0.id) }
}

/// The empty chat, right after setup: the ways to send, as the first messages of the chat (real screenshots, tap marked).
/// Gone once something has been sent; Gear › How to Use keeps them.
struct Tips: View {
    @State private var showing: Tip?
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("YummyOrange").font(.caption.weight(.medium)).foregroundStyle(.secondary).frame(maxWidth: .infinity).padding(.vertical, 8)
            bubble("Copy anything on this iPhone. It’s on your Mac in a blink.")
            shot(Tip.named("copy")); bubble("Photos: Share › Copy Photo")
            shot(Tip.named("video")); bubble("Videos: Share › YummyOrange")
            bubble("And ⌘C on your Mac shows up here.")
            bubble("Later, swipe any bubble left to copy it again.")
        }
        .padding(.trailing, 56)
        .sheet(item: $showing) { t in NavigationStack { TipCard(tip: t).toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showing = nil } } } }.tint(Color("BrandText")) }
    }
    private func bubble(_ s: String) -> some View {
        Text(s).font(.body).padding(.horizontal, 14).padding(.vertical, 9)
            .background(Color(.systemGray5), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
    private func shot(_ t: Tip) -> some View {
        Button { showing = t } label: {
            Image(t.image).resizable().scaledToFill().frame(width: 220, height: 200).clipped()
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color(.separator), lineWidth: 0.5))
        }
        .buttonStyle(Pressable()).accessibilityLabel(Text("\(t.title): \(t.line)"))
    }
}

struct TipRow: View {
    let tip: Tip; var small = false
    /// Still to do (Allow Paste, until it's allowed): a red dot by the arrow.
    var alert = false
    var body: some View {
        HStack(spacing: 14) {
            Group {
                if tip.demo != nil {
                    // A moving picture's card: its gesture as a symbol.
                    Image(systemName: tip.symbol).font(.system(size: 22, weight: .medium)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(LinearGradient(colors: [Color("Brand"), Color("Brand").opacity(0.75)], startPoint: .top, endPoint: .bottom))
                } else { Image(tip.image).resizable().scaledToFill() }
            }
                .frame(width: small ? 58 : 52, height: small ? 76 : 96, alignment: small ? .center : .top).clipped()
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Color(.separator), lineWidth: 0.5))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(tip.title).font(.headline).foregroundStyle(.primary)
                Text(tip.line).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            if alert { AlertDot() }
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(.tertiary)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

/// The Guide (the ? button, and Settings): one card per way, in sections.
struct HowToUse: View {
    @ObservedObject private var paste: Sync = sync
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Tip.sections, id: \.title) { section in
                    Text(section.title).font(.footnote.weight(.semibold)).foregroundStyle(.secondary).textCase(.uppercase)
                        .padding(.horizontal, 8).padding(.top, section.title == Tip.sections[0].title ? 0 : 14)
                    ForEach(section.ids, id: \.self) { id in
                        let t = Tip.named(id)
                        NavigationLink { if t.demo == .paste { AllowPasteView(sync: sync) } else { TipCard(tip: t) } } label: { TipRow(tip: t, alert: t.demo == .paste && !paste.allowed) }.buttonStyle(.plain)
                            .accessibilityValue(t.demo == .paste && !paste.allowed ? "Not allowed" : "")
                    }
                }
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Guide").navigationBarTitleDisplayMode(.inline)
    }
}

/// One way: the screenshot with the tap marked, then two steps.
struct TipCard: View {
    let tip: Tip
    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                if let d = tip.demo { demo(d) } else {
                    Image(tip.image).resizable().scaledToFit().frame(maxHeight: 470)
                        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(Color.primary, lineWidth: 6))
                        .shadow(color: .black.opacity(0.18), radius: 16, y: 10)
                        .accessibilityLabel(Text("Screenshot: \(tip.line)"))
                }
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(tip.steps.enumerated()), id: \.offset) { k, s in
                        HStack(spacing: 12) {
                            Text("\(k + 1)").font(.subheadline.weight(.bold)).foregroundStyle(.white)
                                .frame(width: 30, height: 30).background(Color("Brand"), in: Circle())
                            Text(s).font(.body.weight(.medium))
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(24)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(tip.title).navigationBarTitleDisplayMode(.inline)
    }
    @ViewBuilder private func demo(_ d: Demo) -> some View {
        switch d {
        case .paste: PasteWalkthrough(steps: false)
        case .swipe: SwipeCopyDemo()
        case .hold: HoldMenuDemo()
        case .select: SelectDemo()
        case .open: OpenCloseDemo()
        }
    }
}
