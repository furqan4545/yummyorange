import AVFoundation
import AVKit
import SwiftUI

/// The small Picture in Picture window. While it shows, iOS lets this app read and fill the clipboard from the background.
/// It must not keep the screen on: the phone still locks by itself.
final class LittleWindow: NSObject, AVPictureInPictureControllerDelegate, AVPictureInPictureSampleBufferPlaybackDelegate {
    static let shared = LittleWindow()
    let layer = AVSampleBufferDisplayLayer()
    private var pip: AVPictureInPictureController?, timer: Timer?, watch: NSKeyValueObservation?, leaving: NSObjectProtocol?, coming: NSObjectProtocol?
    private(set) var showing = false
    var changed: (String) -> Void = { _ in }
    /// What it says now. Change it with show().
    private(set) var look = Glass(title: "YummyOrange", detail: "", symbol: "doc.on.clipboard", progress: nil, tone: .idle)
    /// The window's shape, width over height. iOS decides it; the picture follows what iOS reports, so it fills the window with no bars.
    private(set) var aspect = CGFloat(UserDefaults.standard.object(forKey: "windowAspect") as? Double ?? 4)
    /// The running animation: when it began, the colour it comes from, whether light sweeps across. Frames go out only while it runs.
    private var began = 0.0, from: Tone?, shining = false, anim: Timer?, still: CVPixelBuffer?, dirty = true
    private static let length = 1.4

    /// Shows a new state. `shine`: something just happened (it arrived, it's on the Mac), so light sweeps across the glass.
    func show(_ title: String, _ detail: String, progress: Double? = nil, symbol: String, tone: Tone, shine: Bool = false) {
        let new = Glass(title: title, detail: detail, symbol: symbol, progress: progress, tone: tone)
        guard new != look || shine else { return }
        if shine || new.tone != look.tone { from = look.tone; began = CACurrentMediaTime(); shining = shine; animate() }
        look = new; dirty = true
        if anim == nil { draw() }
    }
    /// Frames at 30 a second for the length of the animation, then none until something changes.
    private func animate() {
        guard anim == nil else { return }
        let t = Timer(timeInterval: 1.0 / 30, repeats: true) { [weak self] t in
            guard let self else { return t.invalidate() }
            if CACurrentMediaTime() - self.began > Self.length { t.invalidate(); self.anim = nil; self.dirty = true }
            self.draw()
        }
        RunLoop.main.add(t, forMode: .common); anim = t
    }
    /// Where the animation is: the colour turns in 0.35 s; with light: the bead pops in on a critically damped spring (no bounce:
    /// nothing was thrown), the colour blooms out of it and fades, and the light crosses in 0.9 s. Reduce Motion: the colour only.
    private func moment(_ now: Double) -> Glass.Moment {
        let t = now - began
        guard began > 0, t < Self.length else { return Glass.Moment() }
        var m = Glass.Moment(from: from, mix: 1 - pow(1 - min(t / 0.35, 1), 3))
        if shining && !UIAccessibility.isReduceMotionEnabled {
            let s = (t - 0.08) / 0.9
            m.shine = s > 0 && s < 1 ? (s < 0.5 ? 4 * s * s * s : 1 - pow(-2 * s + 2, 3) / 2) : nil
            let w = 2 * Double.pi / 0.35; m.pop = 1 - 0.18 * (1 + w * t) * exp(-w * t)
            m.bloom = t < 0.15 ? t / 0.15 : max(0, 1 - (t - 0.15) / (Self.length - 0.15))
        } else { m.bloom = (shining ? 0.6 : 0.3) * max(0, 1 - t / 0.9) }
        return m
    }

    /// Ready to appear by itself when the person leaves the app.
    func arm(_ on: Bool) {
        guard on else { pip?.canStartPictureInPictureAutomaticallyFromInline = false; pip?.stopPictureInPicture(); timer?.invalidate(); timer = nil; try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation); return }
        guard timer == nil, AVPictureInPictureController.isPictureInPictureSupported() else { return }
        layer.preventsDisplaySleepDuringVideoPlayback = false; layer.videoGravity = .resizeAspect
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.mixWithOthers]); try? AVAudioSession.sharedInstance().setActive(true)
        draw(); let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in self?.draw() }; RunLoop.main.add(t, forMode: .common); timer = t
        let p = pip ?? AVPictureInPictureController(contentSource: .init(sampleBufferDisplayLayer: layer, playbackDelegate: self))
        p.delegate = self; p.canStartPictureInPictureAutomaticallyFromInline = true; p.requiresLinearPlayback = true; pip = p
        // iOS's video buttons (play/pause, skip 10 s, LIVE, the time line) mean nothing here: only close and back-to-app stay.
        // Not public API: set only while this iOS still has it (otherwise it would crash), and the App Store may object to it.
        let key = "controlsStyle", setter = "set" + key.prefix(1).uppercased() + key.dropFirst() + ":"
        if p.responds(to: NSSelectorFromString(setter)) { p.setValue(1, forKey: key); changed("window: video buttons hidden") } else { changed("window: can't hide video buttons on this iOS") }
        // Without a running clock and a fresh answer to "is it playing?" older systems think it is paused and don't open the window.
        if layer.controlTimebase == nil { var tb: CMTimebase?; CMTimebaseCreateWithSourceClock(allocator: nil, sourceClock: CMClockGetHostTimeClock(), timebaseOut: &tb); if let tb { CMTimebaseSetTime(tb, time: CMClockGetTime(CMClockGetHostTimeClock())); CMTimebaseSetRate(tb, rate: 1); layer.controlTimebase = tb } }
        p.invalidatePlaybackState()
        watch = p.observe(\.isPictureInPicturePossible, options: [.initial, .new]) { [weak self] p, _ in let ok = p.isPictureInPicturePossible; DispatchQueue.main.async { self?.changed("window possible \(ok)"); if ok { p.invalidatePlaybackState() } } }
        // Like a video app: opening YummyOrange (its icon, the window's back button, the app switcher) puts the window away,
        // since the app itself is on screen; leaving the app brings it back by itself.
        if coming == nil { coming = NotificationCenter.default.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            self.putAway(); if self.held { self.held = false; self.pip?.canStartPictureInPictureAutomaticallyFromInline = true }
        } }
        // iOS 16 doesn't always open it by itself when the person leaves.
        if #unavailable(iOS 17), leaving == nil { leaving = NotificationCenter.default.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { [weak self] _ in guard let self, !self.showing, !self.held, self.timer != nil else { return }; self.open() } }
    }
    /// The app is sending the person to its own page in Settings for a moment (Open Settings): the window stays shut for that
    /// trip, so it doesn't cover the setting they went to change, and opens by itself again the next time they leave the app.
    func holdForSettings() {
        guard let p = pip, timer != nil else { return }
        held = true; p.canStartPictureInPictureAutomaticallyFromInline = false; changed("window: held while in Settings")
    }
    private var held = false
    func open() { if pip?.isPictureInPicturePossible != true { changed("window not possible") }; pip?.startPictureInPicture() }
    /// The app is in front: the window goes. It stays ready to come back by itself when the person leaves.
    func putAway() {
        guard let p = pip, p.isPictureInPictureActive || showing, UIApplication.shared.applicationState == .active else { return }
        changed("window: app opened, putting it away"); p.stopPictureInPicture()
    }
    /// The picture: sharp at the window's largest size, the window's shape.
    private var pixels: (w: Int, h: Int) { let w = 1200; return (w, Int((CGFloat(w) / aspect).rounded()) & ~1) }
    private func render(_ m: Glass.Moment) -> CVPixelBuffer? {
        var b: CVPixelBuffer?; let (w, h) = pixels
        CVPixelBufferCreate(nil, w, h, kCVPixelFormatType_32BGRA, [kCVPixelBufferIOSurfacePropertiesKey: [:], kCVPixelBufferCGBitmapContextCompatibilityKey: true] as CFDictionary, &b)
        guard let b else { return nil }
        CVPixelBufferLockBaseAddress(b, []); defer { CVPixelBufferUnlockBaseAddress(b, []) }
        guard let g = CGContext(data: CVPixelBufferGetBaseAddress(b), width: w, height: h, bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(b), space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue) else { return nil }
        g.translateBy(x: 0, y: CGFloat(h)); g.scaleBy(x: 1, y: -1)
        look.draw(g, CGSize(width: w, height: h), m)
        return b
    }
    /// One frame: a fresh one while animating or after a change, else the same still picture again (nothing redrawn).
    private func draw() {
        let moving = anim != nil, b: CVPixelBuffer
        if !moving, !dirty, let still { b = still } else {
            guard let n = render(moving ? moment(CACurrentMediaTime()) : Glass.Moment()) else { return }
            b = n; if !moving { still = n; dirty = false }
        }
        var f: CMVideoFormatDescription?, s: CMSampleBuffer?
        CMVideoFormatDescriptionCreateForImageBuffer(allocator: nil, imageBuffer: b, formatDescriptionOut: &f)
        var t = CMSampleTimingInfo(duration: .invalid, presentationTimeStamp: CMClockGetTime(CMClockGetHostTimeClock()), decodeTimeStamp: .invalid)
        guard let f else { return }
        CMSampleBufferCreateReadyWithImageBuffer(allocator: nil, imageBuffer: b, formatDescription: f, sampleTiming: &t, sampleBufferOut: &s)
        guard let s else { return }
        if let a = CMSampleBufferGetSampleAttachmentsArray(s, createIfNecessary: true) {
            CFDictionarySetValue(unsafeBitCast(CFArrayGetValueAtIndex(a, 0), to: CFMutableDictionary.self), Unmanaged.passUnretained(kCMSampleAttachmentKey_DisplayImmediately).toOpaque(), Unmanaged.passUnretained(kCFBooleanTrue).toOpaque())
        }
        if #available(iOS 17, *) {
            if layer.sampleBufferRenderer.status == .failed { layer.sampleBufferRenderer.flush() }
            layer.sampleBufferRenderer.enqueue(s)
        } else { if layer.status == .failed { layer.flush() }; layer.enqueue(s) }
    }
    private func set(_ on: Bool, _ s: String) { showing = on; changed(s) }
    func pictureInPictureController(_ c: AVPictureInPictureController, failedToStartPictureInPictureWithError e: Error) { set(false, "window failed \((e as NSError).code)") }
    func pictureInPictureControllerDidStartPictureInPicture(_ c: AVPictureInPictureController) { set(true, "window open") }
    func pictureInPictureControllerDidStopPictureInPicture(_ c: AVPictureInPictureController) { set(false, "window closed") }
    func pictureInPictureController(_ c: AVPictureInPictureController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler done: @escaping (Bool) -> Void) { changed("window: back to app"); done(true) }
    /// Nothing ever pauses (iOS won't let a press here open the app: it refuses an app opening itself from the background).
    func pictureInPictureController(_ c: AVPictureInPictureController, setPlaying playing: Bool) { DispatchQueue.main.async { c.invalidatePlaybackState() } }
    func pictureInPictureControllerTimeRangeForPlayback(_ c: AVPictureInPictureController) -> CMTimeRange { CMTimeRange(start: .negativeInfinity, duration: .positiveInfinity) }
    func pictureInPictureControllerIsPlaybackPaused(_ c: AVPictureInPictureController) -> Bool { false }
    /// The window's real size: its shape becomes the picture's, so a window iOS draws squarer than the picture has no bars.
    func pictureInPictureController(_ c: AVPictureInPictureController, didTransitionToRenderSize s: CMVideoDimensions) {
        DispatchQueue.main.async { [self] in
            guard s.width > 0, s.height > 0 else { return }
            changed("window size \(s.width)x\(s.height)")
            let a = min(max(CGFloat(s.width) / CGFloat(s.height), 1.2), 5)
            guard abs(a - aspect) / aspect > 0.03 else { return }
            aspect = a; UserDefaults.standard.set(Double(a), forKey: "windowAspect"); dirty = true; if anim == nil { draw() }
        }
    }
    func pictureInPictureController(_ c: AVPictureInPictureController, skipByInterval i: CMTime, completion: @escaping () -> Void) { completion() }
}
/// The same picture inside the app; iOS grows the window out of it.
struct WindowView: UIViewRepresentable {
    final class Host: UIView { override func layoutSubviews() { super.layoutSubviews(); CATransaction.begin(); CATransaction.setDisableActions(true); LittleWindow.shared.layer.frame = bounds; CATransaction.commit() } }
    func makeUIView(context: Context) -> UIView { let v = Host(); v.layer.addSublayer(LittleWindow.shared.layer); return v }
    func updateUIView(_ v: UIView, context: Context) {}
}
