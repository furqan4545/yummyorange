import AppKit
import UniformTypeIdentifiers

/// Made-up copies for `--snapshot phone-menu` and the self-tests: a text from the iPhone, a photo, a video and a PDF
/// sent to it, drawn here (no real file is read).
enum PhoneSamples {
    static let text = "Meet at the north gate at 7:30. Bring the blue folder."

    static func fill(_ history: PhoneHistory, now: Date = Date()) {
        func at(_ minutesAgo: Double) -> Date { now.addingTimeInterval(-minutesAgo * 60) }
        history.record(.init(id: UUID(), fromIPhone: true, date: at(1), kind: "Text", text: text, size: text.utf8.count))
        let photo = UUID(), video = UUID(), pdf = UUID()
        if write(picture(), "public.heic", to: history.folder(for: photo).appendingPathComponent("IMG_2041.HEIC")) {
            history.record(.init(id: photo, fromIPhone: true, date: at(3), kind: "Photo", name: "IMG_2041.HEIC", size: 2_300_000, files: ["IMG_2041.HEIC"]))
        }
        let movie = history.folder(for: video).appendingPathComponent("IMG_2043.MOV")
        if (try? FileManager.default.createDirectory(at: movie.deletingLastPathComponent(), withIntermediateDirectories: true)) != nil,
           FileManager.default.createFile(atPath: movie.path, contents: Data()) {
            history.record(.init(id: video, fromIPhone: true, date: at(6), kind: "Video", name: "IMG_2043.MOV", size: 60_000_000, files: ["IMG_2043.MOV"]))
        }
        if invoice(to: history.folder(for: pdf).appendingPathComponent("Invoice-114.pdf")) {
            history.record(.init(id: pdf, fromIPhone: false, date: at(9), kind: "File", name: "Invoice-114.pdf", size: 1_100_000, files: ["Invoice-114.pdf"]))
        }
    }

    /// A picture with a name far longer than the panel is wide (as some apps name their exports).
    static func longName(_ history: PhoneHistory, now: Date = Date()) {
        let id = UUID(), name = "Rx1Qwqy7B2hLUJBddB4AUSXzbctTLLB_xFrhpsKlTE7cdg059JnYjM9XhHoReVtaHAi4GgdSe6AWen8s7l_dNBWNkissdjZz_Auzzp49K9nCo.png"
        if write(picture(), "public.png", to: history.folder(for: id).appendingPathComponent(name)) {
            history.record(.init(id: id, fromIPhone: false, date: now.addingTimeInterval(-30), kind: "Photo", name: name, size: 217_000, files: [name]))
        }
    }

    /// A sunset over hills.
    private static func picture() -> CGImage? {
        let w = 400, h = 300
        guard let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        let sky = CGGradient(colorsSpace: nil, colors: [NSColor(red: 0.98, green: 0.78, blue: 0.55, alpha: 1).cgColor,
                                                        NSColor(red: 0.62, green: 0.48, blue: 0.78, alpha: 1).cgColor] as CFArray, locations: [0, 1])!
        c.drawLinearGradient(sky, start: .zero, end: CGPoint(x: 0, y: h), options: [])
        c.setFillColor(NSColor(red: 1, green: 0.9, blue: 0.7, alpha: 1).cgColor)
        c.fillEllipse(in: CGRect(x: 230, y: 110, width: 70, height: 70))
        for (shade, peaks) in [(0.45, [(0, 90), (120, 190), (260, 120), (400, 170)]), (0.3, [(0, 60), (160, 130), (320, 70), (400, 100)])] {
            c.setFillColor(NSColor(red: shade, green: shade * 0.7, blue: shade * 1.3, alpha: 1).cgColor)
            c.move(to: .zero)
            for (x, y) in peaks { c.addLine(to: CGPoint(x: x, y: y)) }
            c.addLine(to: CGPoint(x: w, y: 0)); c.closePath(); c.fillPath()
        }
        return c.makeImage()
    }

    private static func write(_ image: CGImage?, _ type: String, to url: URL) -> Bool {
        guard let image, (try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)) != nil,
              let d = CGImageDestinationCreateWithURL(url as CFURL, type as CFString, 1, nil) else { return false }
        CGImageDestinationAddImage(d, image, nil)
        return CGImageDestinationFinalize(d)
    }

    /// A one-page invoice.
    private static func invoice(to url: URL) -> Bool {
        guard (try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)) != nil else { return false }
        var box = CGRect(x: 0, y: 0, width: 420, height: 595)
        guard let c = CGContext(url as CFURL, mediaBox: &box, nil) else { return false }
        c.beginPDFPage(nil)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: c, flipped: false)
        ("Invoice 114" as NSString).draw(at: CGPoint(x: 40, y: 520), withAttributes: [.font: NSFont.boldSystemFont(ofSize: 28)])
        for (n, line) in ["Garden Studio", "Design work, November", "Total  €1,140.00"].enumerated() {
            (line as NSString).draw(at: CGPoint(x: 40, y: 470 - CGFloat(n) * 26), withAttributes: [.font: NSFont.systemFont(ofSize: 15)])
        }
        NSGraphicsContext.restoreGraphicsState()
        c.endPDFPage(); c.closePDF()
        return true
    }
}
