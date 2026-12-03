import SwiftUI

@main struct YummyOrangeApp: App {
    @UIApplicationDelegateAdaptor(Delegate.self) var delegate
    @State private var ready = Setup.done
    var body: some Scene {
        WindowGroup {
            Group {
                if UserDefaults.standard.bool(forKey: "copySignGallery") { CopySignGallery() }
                else if let d = UserDefaults.standard.string(forKey: "demoStoryboard") { DemoStoryboard(name: d) }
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
