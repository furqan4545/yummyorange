import SwiftUI

@main struct YummyOrangeApp: App {
    @UIApplicationDelegateAdaptor(Delegate.self) var delegate
    @State private var ready = Setup.done
    var body: some Scene {
        WindowGroup {
            Group {
                if UserDefaults.standard.bool(forKey: "copySignGallery") { CopySignGallery() }
                else if let d = UserDefaults.standard.string(forKey: "demoStoryboard") { DemoStoryboard(name: d) }
                // Tests only (launch argument -guideNow YES): the Guide as the ? button opens it.
                else if UserDefaults.standard.bool(forKey: "guideNow") { NavigationStack { HowToUse() } }
                else if ready {
                    ZStack {
                        // The floating window's picture lives here, under the chat: iOS lifts it out when the person leaves the app.
                        WindowView().frame(height: 80).frame(maxHeight: .infinity, alignment: .top).accessibilityHidden(true)
                        ChatView(sync: sync)
                    }
                    .onAppear { LittleWindow.shared.arm(sync.on && UserDefaults.standard.object(forKey: "windowOn") as? Bool ?? true) }
                } else {
                    SetupView(sync: sync) { withAnimation(.spring(response: 0.45, dampingFraction: 1)) { ready = true } }
                }
            }
            .onAppear {
                History.shared.follow(sync)
                // Tests only (launch argument -openSettingsNow YES): straight to this app's page in Settings, as Allow Paste does.
                if UserDefaults.standard.bool(forKey: "openSettingsNow") { DispatchQueue.main.asyncAfter(deadline: .now() + 1) { UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!) } }
                // Tests only (launch argument -rowTest own|detect|none): what puts Paste from Other Apps on this app's page.
                if let t = UserDefaults.standard.string(forKey: "rowTest") { RowTest.run(t) }
                // Tests only (launch argument -writeOwn YES): this app's own copy on the clipboard, as when a Mac copy came in.
                if UserDefaults.standard.bool(forKey: "writeOwn") { sync.echo { UIPasteboard.general.string = "Written by YummyOrange" } }
            }
            .onOpenURL { _ in }
        }
    }
}

/// Tests only (launch argument -copySignGallery YES): the swipe's copy sign and the lifting page at fixed steps.
struct CopySignGallery: View {
    private let signs: [(String, CGFloat, Bool)] = [("pull 20%", 0.2, false), ("pull 50%", 0.5, false), ("pull 90%", 0.9, false), ("far enough", 1, true)]
    private let lifts: [CGFloat] = [0.05, 0.15, 0.3, 0.45, 0.6, 0.75, 0.9, 1]
    var body: some View {
        VStack(spacing: 26) {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(96)), count: 4), spacing: 26) {
            ForEach(signs.indices, id: \.self) { i in
                VStack(spacing: 14) { CopySign(shown: signs[i].1, on: signs[i].2, bounce: false).padding(.top, 40); Text(signs[i].0).font(.caption2).foregroundStyle(.secondary) }
            }
        }
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(96)), count: 4), spacing: 26) {
            ForEach(lifts.indices, id: \.self) { i in
                VStack(spacing: 14) {
                    ZStack { CopySign(shown: max(0, 1 - lifts[i] * 1.6), on: true, bounce: false); CopyPage(lift: lifts[i]) }.padding(.top, 40)
                    Text("let go \(Int(lifts[i] * 100))%").font(.caption2).foregroundStyle(.secondary)
                }
            }
        }
        }
        .padding(.top, 80)
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

/// Tests only: on a freshly installed app (iOS has never asked it about paste), do one thing with the clipboard, then open this
/// app's page in Settings, where the test looks for Paste from Other Apps. own: read back a copy this app wrote itself (iOS
/// never asks about that). detect: only ask what kind of thing is there (iOS never asks about that either). none: nothing.
enum RowTest {
    static func run(_ t: String) {
        let pb = UIPasteboard.general
        if t == "own" { pb.string = "YummyOrange row test" }
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) {
            let began = Date(); var what = "nothing read"
            if t == "own" { what = "read own: \(pb.string ?? "nil")" }
            if t == "detect" {
                let g = DispatchGroup(); g.enter()
                pb.detectPatterns(for: [.probableWebURL, .number, .probableWebSearch]) { r in what = "detect: \(r)"; g.leave() }
                g.wait()
            }
            let took = Date().timeIntervalSince(began)
            DispatchQueue.main.async {
                sync.say(String(format: "row test %@: %@ in %.2f s", t, what, took))
                UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
            }
        }
    }
}
