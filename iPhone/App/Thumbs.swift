import AVFoundation
import QuickLookThumbnailing
import SwiftUI
import UIKit

/// Pictures for the bubbles: a photo's own pixels, a video's first frame, a document's first page. Made once, kept in memory.
@MainActor final class Thumbs {
    static let shared = Thumbs()
    private let cache = NSCache<NSURL, UIImage>()
    func cached(_ u: URL) -> UIImage? { cache.object(forKey: u as NSURL) }
    func make(_ u: URL, side: CGFloat) async -> UIImage? {
        if let i = cached(u) { return i }
        let r = QLThumbnailGenerator.Request(fileAt: u, size: CGSize(width: side, height: side), scale: UIScreen.main.scale, representationTypes: .thumbnail)
        let i = try? await QLThumbnailGenerator.shared.generateBestRepresentation(for: r).uiImage
        if let i { cache.setObject(i, forKey: u as NSURL) }
        return i
    }
    /// "0:11" for a video, nil for anything else.
    nonisolated static func duration(_ u: URL) async -> String? {
        guard let d = try? await AVURLAsset(url: u).load(.duration), d.seconds.isFinite, d.seconds > 0 else { return nil }
        let s = Int(d.seconds.rounded()); return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60) : String(format: "%d:%02d", s / 60, s % 60)
    }
}

/// A file's picture, filling its frame.
struct Thumb: View {
    let url: URL
    var side: CGFloat = 480
    @State private var image: UIImage?
    var body: some View {
        // Takes the size it's given and fills it: the picture never sets the size. A tall picture is cut to the frame, and so is
        // where it can be touched: without that, the hidden part of a tall screenshot caught touches meant for the bubble above it.
        Color(.secondarySystemFill)
            .overlay { if let image { Image(uiImage: image).resizable().scaledToFill().accessibilityHidden(true) } }
            .clipped()
            .contentShape(Rectangle())
        .task(id: url) { image = Thumbs.shared.cached(url); if image == nil { image = await Thumbs.shared.make(url, side: side) } }
    }
}
