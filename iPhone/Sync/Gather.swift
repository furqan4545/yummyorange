import Foundation
import UniformTypeIdentifiers

/// Files out of item providers (the share sheet, or the photo picker in the app): each asked for in its own form
/// (a video as a video), and moved rather than copied. What couldn't be handed over is counted, never left out in silence.
enum Gather {
    /// The file form to ask for: a video or photo as it is, else any file.
    static func type(_ p: NSItemProvider) -> String? {
        let ts = p.registeredTypeIdentifiers
        for want in [UTType.movie, .image, .pdf, .data] { if let t = ts.first(where: { UTType($0)?.conforms(to: want) ?? false }) { return t } }
        return ts.first
    }
    /// Progress is the providers' own (Photos may be downloading the original from iCloud Photos). Done on the main thread: the files, and how many couldn't be had.
    static func files(_ ps: [NSItemProvider], into dir: URL, progress: @escaping (Double) -> Void, done: @escaping ([URL], Int) -> Void) {
        let g = DispatchGroup(), lock = NSLock(), all = Progress(totalUnitCount: Int64(max(ps.count, 1))); var got: [Int: URL] = [:], missing = 0
        for (i, p) in ps.enumerated() {
            guard let t = type(p) else { lock.lock(); missing += 1; lock.unlock(); continue }
            g.enter()
            let one = p.loadFileRepresentation(forTypeIdentifier: t) { u, _ in
                defer { g.leave() }
                guard let u else { lock.lock(); missing += 1; lock.unlock(); return }
                let ext = u.pathExtension.isEmpty ? (UTType(t)?.preferredFilenameExtension ?? "data") : u.pathExtension
                var name = p.suggestedName ?? u.deletingPathExtension().lastPathComponent
                if (name as NSString).pathExtension.isEmpty { name += "." + ext }
                let to = dir.appendingPathComponent("\(i)").appendingPathComponent(name)
                try? FileManager.default.createDirectory(at: to.deletingLastPathComponent(), withIntermediateDirectories: true)
                // The file handed over is ours until this returns: moving it is instant, copying is the fallback.
                guard (try? FileManager.default.moveItem(at: u, to: to)) != nil || (try? FileManager.default.copyItem(at: u, to: to)) != nil else { lock.lock(); missing += 1; lock.unlock(); return }
                lock.lock(); got[i] = to; lock.unlock()
            }
            all.addChild(one, withPendingUnitCount: 1)
        }
        let watch = Timer(timeInterval: 0.2, repeats: true) { _ in progress(all.fractionCompleted) }
        RunLoop.main.add(watch, forMode: .common)
        g.notify(queue: .main) { watch.invalidate(); lock.lock(); let fs = got.keys.sorted().map { got[$0]! }, m = missing; lock.unlock(); done(fs, m) }
    }
}
