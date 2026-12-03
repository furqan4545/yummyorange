import SwiftUI

enum Setup {
    static var done: Bool {
        get { UserDefaults.standard.bool(forKey: "setupDone") }
        set { UserDefaults.standard.set(newValue, forKey: "setupDone") }
    }
}

/// First launch: four screens, one button each. The second one is where iOS asks about the local network and Bluetooth.
struct SetupView: View {
    @ObservedObject var sync: Sync
    var finished: () -> Void
    @State private var page = 0
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var calm
    @State private var sentToSettings = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 40)
            Group {
                switch page {
                case 0: screen(Welcome(), "One clipboard", "Copy on your iPhone, paste on your Mac. And back.")
                case 1: screen(FindMac(), "Find your Mac", "Open YummyOrange on your Mac.\nThey find each other nearby.")
                case 2: screen(PasteWalkthrough(steps: false, allowed: sync.allowed).frame(width: 320), sync.allowed ? "Paste allowed" : "Allow paste",
                               sync.allowed ? "Copies now go both ways by themselves." : "Without it, iPhone asks you every time you copy.")
                default: screen(WindowArt(), "Keep it open", "This little window keeps copies flowing in other apps. Slide it to the edge to tuck it away.")
                }
            }
            .transition(calm ? .opacity : .asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)).combined(with: .opacity))
            .id(page)
            Spacer()
            HStack(spacing: 8) { ForEach(0..<4) { Circle().fill($0 == page ? Color("Brand") : Color(.tertiaryLabel)).frame(width: 7, height: 7) } }
                .accessibilityHidden(true).padding(.bottom, 22)
            Button(action: next) {
                Text(button).font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 52).background(Color("Brand"), in: Capsule())
            }
            .buttonStyle(Pressable()).padding(.horizontal, 24)
            Button("Not Now") { go(3) }.font(.subheadline).padding(.top, 12).opacity(page == 2 && !sync.allowed && sentToSettings ? 1 : 0)
                .disabled(!(page == 2 && !sync.allowed && sentToSettings))
        }
        .padding(.bottom, 20)
        .background(Color(.systemBackground))
        // Back from Settings: one quick look at the clipboard tells whether paste is allowed (Sync marks it).
        .onChange(of: phase) { if $0 == .active, page == 2 { sync.probe() } }
    }
    private var button: String {
        switch page { case 0, 1: "Continue"; case 2: sync.allowed ? "Continue" : "Open Settings"; default: "Start" }
    }
    private func next() {
        switch page {
        case 0: go(1)
        case 1: sync.on = true; go(2)          // starts Bluetooth and the local network: iOS asks about both now
        case 2:
            if sync.allowed { go(3) } else { sentToSettings = true; UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!) }
        default:
            Setup.done = true; LittleWindow.shared.arm(true); finished()
        }
    }
    private func go(_ p: Int) { withAnimation(calm ? .easeInOut(duration: 0.2) : .spring(response: 0.4, dampingFraction: 1)) { page = p } }
    private func screen(_ art: some View, _ title: String, _ text: String) -> some View {
        VStack(spacing: 0) {
            art.frame(height: 240)
            Text(title).font(.largeTitle.weight(.bold)).padding(.top, 26).padding(.bottom, 10)
            Text(text).font(.body).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal, 32)
        }
        .accessibilityElement(children: .combine)
    }
}

private struct Welcome: View {
    /// A laptop and an iPhone with YummyOrange's line strung between them, a photo and a note hanging on it.
    var body: some View {
        ZStack(alignment: .topLeading) {
            Image(systemName: "laptopcomputer").font(.system(size: 96, weight: .light)).foregroundStyle(.secondary).position(x: 62, y: 110)
            Image(systemName: "iphone").font(.system(size: 86, weight: .light)).foregroundStyle(.secondary).position(x: 262, y: 104)
            Path { p in p.move(to: CGPoint(x: 112, y: 96)); p.addQuadCurve(to: CGPoint(x: 236, y: 92), control: CGPoint(x: 172, y: 150)) }
                .stroke(Color(red: 0.88, green: 0.34, blue: 0.61), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            RoundedRectangle(cornerRadius: 4).fill(LinearGradient(colors: [Color(red: 0.55, green: 0.55, blue: 0.85), Color(red: 0.97, green: 0.7, blue: 0.6)], startPoint: .top, endPoint: .bottom))
                .frame(width: 28, height: 28).overlay(RoundedRectangle(cornerRadius: 4).stroke(.white, lineWidth: 3))
                .rotationEffect(.degrees(-7), anchor: .top).position(x: 152, y: 132)
            RoundedRectangle(cornerRadius: 4).fill(Color(red: 1, green: 0.99, blue: 0.96)).frame(width: 28, height: 28)
                .overlay(Image(systemName: "text.alignleft").font(.system(size: 11, weight: .bold)).foregroundStyle(Color("Brand")))
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(.white, lineWidth: 3))
                .rotationEffect(.degrees(6), anchor: .top).position(x: 192, y: 131)
        }
        .frame(width: 320, height: 200)
        .shadow(color: .black.opacity(0.08), radius: 4, y: 2)
    }
}

private struct FindMac: View {
    @State private var on = false
    @Environment(\.accessibilityReduceMotion) private var calm
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "wave.3.up").font(.system(size: 44, weight: .medium)).foregroundStyle(Color("BrandText"))
                .opacity(on ? 1 : 0.35)
            Image(systemName: "laptopcomputer").font(.system(size: 110, weight: .light)).foregroundStyle(.secondary)
        }
        // A slow, calm pulse while it looks (none with Reduce Motion).
        .onAppear { if !calm { withAnimation(.easeInOut(duration: 1.2).repeatForever()) { on = true } } else { on = true } }
    }
}

private struct WindowArt: View {
    /// The floating window as it looks, drawn by the same code that draws the real one.
    static let strip: UIImage = {
        let size = CGSize(width: 664, height: 166)
        return UIGraphicsImageRenderer(size: size).image { c in
            Glass(title: "On Your Mac", detail: "IMG_2041.HEIC · ⌘V to paste", symbol: "checkmark", progress: nil, tone: .done).draw(c.cgContext, size)
        }
    }()
    var body: some View {
        RoundedRectangle(cornerRadius: 30, style: .continuous)
            .fill(LinearGradient(colors: [Color(red: 0.49, green: 0.55, blue: 0.77), Color(red: 0.78, green: 0.58, blue: 0.72), Color(red: 0.94, green: 0.72, blue: 0.6)], startPoint: .top, endPoint: .bottom))
            .frame(width: 190, height: 236)
            .overlay(alignment: .top) {
                VStack(spacing: 18) {
                    Capsule().fill(.black).frame(width: 56, height: 16).padding(.top, 8)
                    Image(uiImage: Self.strip).resizable().aspectRatio(4, contentMode: .fit).frame(width: 166)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(30), spacing: 12), count: 4), spacing: 12) {
                        ForEach(0..<8, id: \.self) { _ in RoundedRectangle(cornerRadius: 8).fill(.white.opacity(0.5)).frame(width: 30, height: 30) }
                    }
                }
            }
            .shadow(color: .black.opacity(0.15), radius: 18, y: 8)
            .accessibilityHidden(true)
    }
}
