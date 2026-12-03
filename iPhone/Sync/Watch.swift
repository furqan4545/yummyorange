import Foundation
import Network
#if os(macOS)
import CoreWLAN
#endif

/// What a device says about its own connections, and only when they change. On the Mac: whether its Wi-Fi radio is on (the direct link needs it) and whether it's online. On the iPhone: whether it's on a Wi-Fi network, and online.
struct Net: Codable, Equatable { var wifi: Bool, online: Bool }

/// Tells the app when this device's connections change. The system calls it; nothing here polls, so it costs nothing while idle.
final class Watch: NSObject {
    private let path = NWPathMonitor(), changed: (Net) -> Void
    init(_ changed: @escaping (Net) -> Void) {
        self.changed = changed; super.init()
        path.pathUpdateHandler = { [weak self] _ in self?.tell() }
        path.start(queue: .global(qos: .utility))
        #if os(macOS)
        CWWiFiClient.shared().delegate = self; try? CWWiFiClient.shared().startMonitoringEvent(with: .powerDidChange)
        #endif
    }
    deinit {
        path.cancel()
        #if os(macOS)
        try? CWWiFiClient.shared().stopMonitoringAllEvents()
        #endif
    }
    private func tell() {
        let p = path.currentPath
        #if os(macOS)
        let wifi = CWWiFiClient.shared().interface()?.powerOn() ?? false
        #else
        let wifi = p.usesInterfaceType(.wifi)
        #endif
        let n = Net(wifi: wifi, online: p.status == .satisfied)
        DispatchQueue.main.async { self.changed(n) }
    }
}
#if os(macOS)
extension Watch: CWEventDelegate { func powerStateDidChangeForWiFiInterface(withName n: String) { tell() } }
#endif
