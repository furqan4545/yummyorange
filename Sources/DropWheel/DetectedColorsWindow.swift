// Tools › Detected Colors: every color Detect Colors measured, newest first. Click a code to copy it (hex, rgb or
// oklch, ready to paste into CSS, Figma or anywhere); Clear removes them all.
import AppKit
import SwiftUI

final class DetectedColorsWindowController: NSObject {
    static let shared = DetectedColorsWindowController()
    private var window: NSWindow?

    func show() {
        if window == nil { window = Self.makeWindow(store: .shared, detect: { ColorTouchModule.detect() }) }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    static func makeWindow(store: ColorTouchStore, detect: @escaping () -> Void) -> NSWindow {
        let host = NSHostingController(rootView: DetectedColorsView(store: store, detect: detect))
        let window = NSWindow(contentViewController: host)
        window.title = "Detected Colors"
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.setContentSize(NSSize(width: 620, height: 480))
        window.contentMinSize = NSSize(width: 540, height: 320)
        window.isReleasedWhenClosed = false
        if !window.setFrameUsingName("DetectedColors") { window.center() }
        window.setFrameAutosaveName("DetectedColors")
        return window
    }

    /// `--snapshot detected-colors [--opt dark=on] [--opt empty=on]`: the window's content with sample colors, drawn offscreen.
    static func snapshotView(dark: Bool, empty: Bool) -> NSView {
        let store = ColorTouchStore(defaults: SettingsMemoryStore())
        if !empty {
            let t = Date(timeIntervalSinceReferenceDate: 787_000_000)
            for (i, (c, screen)) in [((0.82, 0.149, 0.224), false), ((1.0, 0.773, 0.184), false), ((0.106, 0.165, 0.29), false),
                                     ((1.0, 0.412, 0.706), true), ((0.957, 0.851, 0.69), false)].enumerated() {
                store.add(c, screen: screen, light: nil, when: t.addingTimeInterval(Double(i) * 90))
            }
        }
        let host = NSHostingView(rootView: DetectedColorsView(store: store, detect: {}))
        host.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        host.frame = NSRect(x: 0, y: 0, width: 620, height: 480)
        host.layoutSubtreeIfNeeded()
        return host
    }
}

struct DetectedColorsView: View {
    @ObservedObject var store: ColorTouchStore
    var detect: () -> Void
    // WelcomeState: SwiftUI's @State, which this SDK's command-line tools can't expand (WelcomeView.swift).
    @WelcomeState private var askClear = false
    @WelcomeState private var copied: String? = nil          // the code just copied, which shows a check for a moment

    var body: some View {
        VStack(spacing: 0) {
            if store.picks.isEmpty { empty } else { list }
            Divider()
            HStack(spacing: 10) {
                if !store.picks.isEmpty {
                    Text(store.picks.count == 1 ? "1 color" : "\(store.picks.count) colors")
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Clear…") { askClear = true }
                    .disabled(store.picks.isEmpty)
                Button("Detect Colors", action: detect)
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 16).padding(.vertical, 12)
        }
        .frame(minWidth: 540, minHeight: 320)
        .background(Color(nsColor: .windowBackgroundColor))
        .alert("Clear all detected colors?", isPresented: $askClear) {
            Button("Clear", role: .destructive) { store.clear() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(store.picks.count == 1 ? "This removes the color. You can't undo this." : "This removes all \(store.picks.count) colors. You can't undo this.")
        }
    }

    private var empty: some View {
        VStack(spacing: 8) {
            Image(systemName: "eyedropper.halffull")
                .font(.system(size: 30, weight: .light)).foregroundStyle(.secondary)
            Text("No colors yet").font(.title3.weight(.semibold))
            Text("Choose Detect Colors and hold something against the top of the screen.")
                .foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var list: some View {
        List {
            ForEach(Array(store.picks.reversed())) { p in row(p) }
        }
        .listStyle(.inset)
    }

    private func row(_ p: CTPick) -> some View {
        HStack(spacing: 14) {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color(nsColor: CTColor.ns(p.c)))
                .overlay(RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(Color.primary.opacity(0.12)))
                .frame(width: 46, height: 46)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    code(CTColor.hex(p.c), p, strong: true)
                    code(CTColor.rgbText(p.c), p)
                    code(CTColor.oklch(p.c), p)
                }
                Text(p.caption).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
        .contextMenu {
            Button("Copy Hex") { copy(CTColor.hex(p.c), p) }
            Button("Copy RGB") { copy(CTColor.rgbText(p.c), p) }
            Button("Copy OKLCH") { copy(CTColor.oklch(p.c), p) }
            Divider()
            Button("Delete") { store.remove(p) }
        }
    }

    /// A code you click to copy. Its icon turns into a check for a moment.
    private func code(_ text: String, _ p: CTPick, strong: Bool = false) -> some View {
        let key = p.id + text
        return Button { copy(text, p) } label: {
            HStack(spacing: 5) {
                Text(text)
                    .font(.system(size: 12, weight: strong ? .semibold : .regular, design: .monospaced))
                    .foregroundStyle(.primary)
                Image(systemName: copied == key ? "checkmark" : "doc.on.doc")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(copied == key ? Color.accentColor : .secondary)
                    .frame(width: 12)
            }
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Color.primary.opacity(0.06)))
            .contentShape(Rectangle())
        }
        .buttonStyle(CodeButtonStyle())
        .accessibilityLabel("Copy \(text)")
    }

    private func copy(_ text: String, _ p: CTPick) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        let key = p.id + text
        copied = key
        NSAccessibility.post(element: NSApp as Any, notification: .announcementRequested,
                             userInfo: [.announcement: "Copied \(text)", .priority: NSAccessibilityPriorityLevel.high.rawValue])
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { if copied == key { copied = nil } }
    }
}

/// Answers the press at once: a small scale down while held.
private struct CodeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
