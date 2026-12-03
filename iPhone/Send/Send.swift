import Foundation

/// Test driver hook: only the app has one.
func put(_ k: String, _ i: Int, _ s: Sync) {}

/// "Send to Mac" in the share sheet's list of actions: no screen at all. The files go to the YummyOrange app, which sends them
/// (nearby, or through iCloud) and shows how it goes in its small window. If the app isn't running, they wait for it in the shared folder.
@objc(SendAction) final class SendAction: NSObject, NSExtensionRequestHandling {
    func beginRequest(with context: NSExtensionContext) {
        let ps = (context.inputItems as? [NSExtensionItem] ?? []).flatMap { $0.attachments ?? [] }
        guard !ps.isEmpty, ps.count <= Picker.most else { return context.cancelRequest(withError: CocoaError(.featureUnsupported)) }
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        Gather.files(ps, into: dir, progress: { _ in }) { fs, missing in
            DispatchQueue.global(qos: .userInitiated).async {
                defer { try? FileManager.default.removeItem(at: dir) }
                // Nothing could be handed over: said in the app's Recent list (with the reason), since this action has no screen of its own.
                func no(_ why: String) { Shelf.handFailed(ps.count, why); context.cancelRequest(withError: CocoaError(.fileReadUnknown)) }
                guard let c = Copy.of(files: fs, origin: "iPhone") else { return no("Not sent: Photos couldn’t hand it over") }
                guard c.size < Near.limit else { return no("Not sent: over the 1 GB a copy can carry") }
                guard Shelf.hand(c, fs, left: missing) else { return no("Not sent: couldn’t be handed to YummyOrange") }
                context.completeRequest(returningItems: nil)
            }
        }
    }
}
