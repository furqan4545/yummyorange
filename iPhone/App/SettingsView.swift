import SwiftUI

/// The gear: the Mac, the floating window, the kept history, and the guide.
struct SettingsView: View {
    @ObservedObject var sync: Sync
    @ObservedObject private var history = History.shared
    @Environment(\.dismiss) private var dismiss
    @AppStorage("windowOn") private var windowOn = true
    @State private var bytes: Int64?
    @State private var asking = false
    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "laptopcomputer").font(.title3).foregroundStyle(.secondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(sync.otherDevice ?? "Your Mac")
                            Text(account).font(.footnote).foregroundStyle(.secondary)
                        }
                        Spacer()
                        MacPill.Route(sync: sync)
                    }
                    if let why, why.inSettings {
                        Button("Open Settings") { LittleWindow.shared.holdForSettings(); UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!) }
                    }
                } header: { Text("Mac") } footer: {
                    if let why { Text(why.text) }
                }
                Section {
                    NavigationLink { AllowPasteView(sync: sync) } label: {
                        HStack {
                            Text("Allow Paste")
                            Spacer()
                            PasteState(allowed: sync.allowed)
                        }
                    }
                } footer: { Text("So what you copy in other apps goes to your Mac without iPhone asking each time.") }
                Section {
                    Toggle("Floating Window", isOn: $windowOn).onChange(of: windowOn) { LittleWindow.shared.arm($0) }
                } footer: { Text("Opens when you leave the app, so copies keep flowing.") }
                Section("History") {
                    SwiftUI.Picker("Keep", selection: $history.keep) { ForEach(History.Keep.allCases) { Text($0.rawValue).tag($0) } }
                    LabeledContent("On This iPhone", value: bytes.map { ByteCountFormatter.string(fromByteCount: $0, countStyle: .file) } ?? "…")
                    Button("Delete History…", role: .destructive) { asking = true }
                }
                Section {
                    NavigationLink("Guide") { HowToUse() }
                    Link("Privacy Policy", destination: URL(string: "https://yummyorange.com/privacy")!)
                }
            }
            .navigationTitle("Settings").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .task(id: history.items.count) { bytes = await history.bytes() }
            .confirmationDialog("Delete everything in YummyOrange?", isPresented: $asking, titleVisibility: .visible) {
                Button("Delete History", role: .destructive) { history.deleteAll() }
            } message: { Text("Texts, photos and videos go from this iPhone. Your Mac keeps its own.") }
        }
        .tint(Color("BrandText"))
        .presentationDetents([.large])
    }
    private var account: String {
        switch sync.accountNote { case "Same on Both": "Same Apple Account"; case "Different Accounts": "A different Apple Account"; case "Not Signed In": "iCloud is off"; default: sync.reach.1 ? "Nearby" : "Not connected" }
    }
    /// Why the Mac isn't linked, the most useful first. `inSettings`: the fix is on this app's page in iPhone Settings.
    private var why: (text: String, inSettings: Bool)? {
        guard sync.on, !sync.reach.1 else { return nil }
        let near = sync.near as? PhoneNear
        if sync.cloud == nil { return ("This copy of YummyOrange can’t use iCloud, so it can’t pair with your Mac.", false) }
        if sync.cloudNote == "Not Signed In" { return ("Sign in to iCloud in Settings, with the same Apple Account as your Mac.", false) }
        // Never paired through iCloud: nothing nearby can match until it has (and a Mac seen meanwhile always has another
        // code). Paired before: the key in hand still works nearby without iCloud, so what blocks nearby comes first.
        if !Pairing.settled, case .failed(let w) = Pairing.check { return ("Can’t reach iCloud to pair with your Mac: \(w). Trying again.", false) }
        if !Pairing.settled, Pairing.check == .notYet { return ("Pairing with your Mac through iCloud…", false) }
        if near?.bluetooth == "Not Allowed" { return ("Allow Bluetooth for YummyOrange in Settings, so your Mac can find this iPhone.", true) }
        if near?.localNetworkDenied == true { return ("Allow Local Network for YummyOrange in Settings, so it can reach your Mac over Wi-Fi.", true) }
        if sync.accountNote == "Different Accounts" { return ("Your Mac uses another Apple Account. Sign both in to the same one.", false) }
        if near?.otherMac == true { return ("A Mac on this Wi-Fi has YummyOrange with a different Apple Account. If it’s yours, sign both in to the same one.", false) }
        if near?.bluetooth == "Off" { return ("Bluetooth is off. Turn it on, or join the same Wi-Fi as your Mac.", false) }
        if case .failed(let w) = Pairing.check { return ("Can’t reach iCloud: \(w). Trying again.", false) }
        return ("Open YummyOrange on your Mac and turn on Sync with iPhone in its Settings. It needs the same Apple Account as this iPhone.", false)
    }
}

/// Allow Paste at a glance: red until iPhone pastes without asking, green only once it does.
struct PasteState: View {
    let allowed: Bool
    var body: some View {
        Label(allowed ? "Allowed" : "Not Allowed", systemImage: allowed ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
            .labelStyle(.titleAndIcon).font(.subheadline.weight(allowed ? .regular : .semibold))
            .foregroundStyle(allowed ? Color.okText : Color.alertText)
    }
}

/// The small red dot on the gear (and the Guide's row) while paste isn't allowed.
struct AlertDot: View {
    var body: some View {
        Circle().fill(Color(.systemRed)).frame(width: 9, height: 9)
            .overlay(Circle().stroke(Color(.systemBackground), lineWidth: 1.5))
            .accessibilityHidden(true)
    }
}

extension Color {
    /// Green and red that read as words: Apple's higher-contrast shades on light backgrounds, the system ones on dark.
    static let okText = Color(UIColor { $0.userInterfaceStyle == .dark ? .systemGreen : UIColor(red: 0.141, green: 0.541, blue: 0.239, alpha: 1) })
    static let alertText = Color(UIColor { $0.userInterfaceStyle == .dark ? .systemRed : UIColor(red: 0.843, green: 0, blue: 0.082, alpha: 1) })
}

extension MacPill {
    /// Just the way copies go now: "Wi-Fi", "Bluetooth", "iCloud".
    struct Route: View {
        @ObservedObject var sync: Sync
        var body: some View {
            let p = MacPill(sync: sync)
            HStack(spacing: 4) { Image(systemName: p.routeSymbol); Text(p.routeWord) }
                .font(.subheadline).foregroundStyle(p.routeLive ? Color(red: 0.075, green: 0.478, blue: 0.212) : .secondary)
        }
    }
}
