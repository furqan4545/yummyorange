// Color Touch: the sensors it reads. The light sensor beside the camera (the one macOS uses for True Tone), the
// motion sensor (to pause while the Mac is carried), and the brightness setting. None has a public API; all three
// are read the way brightness utilities read them, and none needs a permission or a password. The camera is never
// opened.
//
// Every setting changed here is put back when the session stops: the light sensor's report rate, and the motion
// sensor, which is off until Color Touch turns it on. (nocamera turned on every motion sensor in the Mac at 100
// readings a second and left them on.)
//
// Based on nocamera by Cody Collier (https://github.com/os6/nocamera), MIT License, Copyright (c) 2026 Cody Collier.
import AppKit
import IOKit
import IOKit.hid

/// The ambient light sensor, read through IOKit's private HID event system: event type 12, fields 7, 8 and 9 are
/// CIE X, Y and Z.
final class CTLightSensor {
    private typealias P = UnsafeMutableRawPointer
    private static let io = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_NOW)
    private static func sym<T>(_ name: String, _ type: T.Type) -> T? {
        guard let io, let s = dlsym(io, name) else { return nil }
        return unsafeBitCast(s, to: type)
    }
    private static let create = sym("IOHIDEventSystemClientCreate", (@convention(c) (P?) -> P?).self)
    private static let copyServices = sym("IOHIDEventSystemClientCopyServices", (@convention(c) (P?) -> Unmanaged<CFArray>?).self)
    private static let copyEvent = sym("IOHIDServiceClientCopyEvent", (@convention(c) (P?, Int64, Int32, Int64) -> Unmanaged<CFTypeRef>?).self)
    private static let getFloat = sym("IOHIDEventGetFloatValue", (@convention(c) (CFTypeRef?, Int32) -> Double).self)
    private static let setProp = sym("IOHIDServiceClientSetProperty", (@convention(c) (P?, CFString, CFTypeRef) -> Bool).self)
    private static let copyProp = sym("IOHIDServiceClientCopyProperty", (@convention(c) (P?, CFString) -> Unmanaged<CFTypeRef>?).self)

    private static let ALS: Int64 = 12                                         // kIOHIDEventTypeAmbientLightSensor
    private static func field(_ i: Int32) -> Int32 { Int32(ALS << 16) | i }

    private var client: P?
    private var services: CFArray?          // keeps the service objects alive while `service` points into it
    private var service: P?
    private var savedIntervals: [(P, CFTypeRef)] = []
    /// The light sensor's own report rate, written down while a session has it changed, so a session that never got to
    /// stop() (a crash, a force quit) can be put right at the next launch or the next find().
    static let savedKey = "colortouch.sensorInterval"

    var isAvailable: Bool { service != nil }

    /// Finds the sensor, preferring one that already reports color. In a dark room a True Tone sensor can read zero
    /// until the screen lights up, so the session checks color again once its page is lit.
    /// `wait`: give a sensor that reads zero (a dark room) up to 0.6 s to report color. Only when opening; a retry from
    /// the frame loop takes what it finds, since the session checks for color again once its page is lit.
    @discardableResult
    func find(wait: Bool = true) -> Bool {
        stop()
        guard let create = Self.create, let copyServices = Self.copyServices, let c = create(nil) else { return false }
        client = c                                                  // released in stop(), whatever happens next
        guard let arr = copyServices(c)?.takeRetainedValue() else { return false }
        services = arr
        let leftOver = UserDefaults.standard.object(forKey: Self.savedKey) as? Int
        var found: [P] = []
        for i in 0..<CFArrayGetCount(arr) {
            guard let raw = CFArrayGetValueAtIndex(arr, i) else { continue }
            let s = P(mutating: raw)
            guard read(s) != nil else { continue }
            // Faster reports while measuring; the old rate goes back in stop().
            let old: CFTypeRef? = leftOver.map { $0 as CFNumber } ?? Self.copyProp?(s, "ReportInterval" as CFString)?.takeRetainedValue()
            if let old {
                savedIntervals.append((s, old))
                if let n = old as? NSNumber { UserDefaults.standard.set(n.intValue, forKey: Self.savedKey) }
            }
            _ = Self.setProp?(s, "ReportInterval" as CFString, 20_000 as CFNumber)
            found.append(s)
        }
        guard !found.isEmpty else { return false }
        func seesColor(_ s: P) -> Bool { (read(s).map { $0.0 + $0.1 + $0.2 } ?? 0) > 0 }
        for _ in 0..<(wait ? 15 : 1) {
            if let s = found.first(where: seesColor) { service = s; return true }
            if wait { usleep(40_000) }
        }
        service = found.first
        return true
    }

    /// At launch: a session that never stopped left the light sensor faster than macOS had it. Put it back.
    static func repairAfterCrash() {
        guard UserDefaults.standard.object(forKey: savedKey) != nil else { return }
        let s = CTLightSensor()
        if s.find(wait: false) { s.stop() } else { UserDefaults.standard.removeObject(forKey: savedKey) }
    }

    func read() -> CTV3? { service.flatMap(read) }

    private func read(_ s: P) -> CTV3? {
        guard let copyEvent = Self.copyEvent, let getFloat = Self.getFloat,
              let e = copyEvent(s, Self.ALS, 0, 0)?.takeRetainedValue() else { return nil }
        return (getFloat(e, Self.field(7)), getFloat(e, Self.field(8)), getFloat(e, Self.field(9)))
    }

    /// Puts the report rate back and lets go of the sensor.
    func stop() {
        for (s, old) in savedIntervals { _ = Self.setProp?(s, "ReportInterval" as CFString, old) }
        if !savedIntervals.isEmpty { UserDefaults.standard.removeObject(forKey: Self.savedKey) }
        savedIntervals = []
        service = nil; services = nil
        if let c = client { Unmanaged<CFTypeRef>.fromOpaque(c).release(); client = nil }
    }

    deinit { stop() }
}

/// The motion sensor: Color Touch pauses while the Mac is carried or tilted. Read-only.
final class CTMotion {
    private(set) var acc: CTV3 = (0, 0, 0)
    private(set) var seen = false
    private var accSlow: CTV3 = (0, 0, 0), energy = 0.0, lastMove = Date.distantPast, shakingSince: Date?
    private var hid: IOHIDManager?
    private var turnedOn: [(io_service_t, CFTypeRef?)] = []
    /// The accelerometer's rate before the session turned it on, written down until stop() puts it back.
    static let savedKey = "colortouch.accelInterval"
    private static func accelServices() -> [io_service_t] {
        var it: io_iterator_t = 0, out: [io_service_t] = []
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("AppleSPUHIDDriver"), &it) == KERN_SUCCESS else { return [] }
        while case let svc = IOIteratorNext(it), svc != 0 {
            let product = IORegistryEntryCreateCFProperty(svc, "Product" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? String
            if product == "accel" { out.append(svc) } else { IOObjectRelease(svc) }
        }
        IOObjectRelease(it)
        return out
    }
    private static func restore(_ svc: io_service_t, _ old: CFTypeRef?) {
        let wasOff = (old as? NSNumber)?.intValue ?? 0 == 0
        IORegistryEntrySetCFProperty(svc, "ReportInterval" as CFString, old ?? (0 as CFNumber))
        if wasOff {
            IORegistryEntrySetCFProperty(svc, "SensorPropertyReportingState" as CFString, 0 as CFNumber)
            IORegistryEntrySetCFProperty(svc, "SensorPropertyPowerState" as CFString, 0 as CFNumber)
        }
    }
    /// At launch: a session that never stopped left the accelerometer on. Turn it back off.
    static func repairAfterCrash() {
        guard let old = UserDefaults.standard.object(forKey: savedKey) as? Int else { return }
        for svc in accelServices() { restore(svc, old as CFNumber); IOObjectRelease(svc) }
        UserDefaults.standard.removeObject(forKey: savedKey)
    }

    func start() {
        guard hid == nil else { return }
        // Only the accelerometer, and only for as long as the session is open.
        let leftOver = UserDefaults.standard.object(forKey: Self.savedKey) as? Int
        for svc in Self.accelServices() {
            let old: CFTypeRef? = leftOver.map { $0 as CFNumber }
                ?? IORegistryEntryCreateCFProperty(svc, "ReportInterval" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue()
            UserDefaults.standard.set((old as? NSNumber)?.intValue ?? 0, forKey: Self.savedKey)
            for (k, v) in [("SensorPropertyReportingState", 1), ("SensorPropertyPowerState", 1), ("ReportInterval", 10_000)] {
                IORegistryEntrySetCFProperty(svc, k as CFString, v as CFNumber)
            }
            turnedOn.append((svc, old))                                   // released in stop()
        }
        let m = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        IOHIDManagerSetDeviceMatching(m, [kIOHIDPrimaryUsagePageKey: 0xFF00, kIOHIDPrimaryUsageKey: 3] as CFDictionary)
        IOHIDManagerRegisterInputReportCallback(m, { ctx, _, _, _, _, report, len in
            guard let ctx, len >= 18 else { return }
            let me = Unmanaged<CTMotion>.fromOpaque(ctx).takeUnretainedValue()
            func i32(_ o: Int) -> Double { var v: Int32 = 0; memcpy(&v, report + o, 4); return Double(Int32(littleEndian: v)) / 65536.0 }
            me.acc = (i32(6), i32(10), i32(14))
            if !me.seen { me.accSlow = me.acc; me.seen = true }
        }, Unmanaged.passUnretained(self).toOpaque())
        IOHIDManagerScheduleWithRunLoop(m, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
        IOHIDManagerOpen(m, IOOptionBits(kIOHIDOptionsTypeNone))
        hid = m
    }

    func stop() {
        if let m = hid {
            IOHIDManagerRegisterInputReportCallback(m, nil, nil)
            IOHIDManagerUnscheduleFromRunLoop(m, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
            IOHIDManagerClose(m, IOOptionBits(kIOHIDOptionsTypeNone))
            hid = nil
        }
        // It was off (no reports) before the session: turn it off again. Otherwise put its old rate back.
        for (svc, old) in turnedOn { Self.restore(svc, old); IOObjectRelease(svc) }
        if !turnedOn.isEmpty { UserDefaults.standard.removeObject(forKey: Self.savedKey) }
        turnedOn = []
        seen = false; energy = 0; lastMove = .distantPast; shakingSince = nil
    }

    /// Moving: sustained motion, not a single bump. Pressing something against the screen, a wobbly table or typing
    /// gives short jolts that fade within a fraction of a second, while carrying or tilting the Mac keeps going. So
    /// this follows a smoothed level of motion (over about a quarter second) with each jolt capped. Call once a frame.
    #if DEBUG
    /// Self-tests: one accelerometer reading, as the sensor would send it.
    func feed(_ a: CTV3) { acc = a; if !seen { accSlow = a; seen = true } }
    #endif

    func moving(_ now: Date) -> Bool {
        guard seen else { return false }
        accSlow = (accSlow.0 + 0.02 * (acc.0 - accSlow.0), accSlow.1 + 0.02 * (acc.1 - accSlow.1), accSlow.2 + 0.02 * (acc.2 - accSlow.2))
        let dx = acc.0 - accSlow.0, dy = acc.1 - accSlow.1, dz = acc.2 - accSlow.2
        let d = min((dx * dx + dy * dy + dz * dz).squareRoot(), 0.3)
        energy += 0.06 * (d - energy)
        // Only motion that keeps going for half a second counts: carrying or tilting the Mac. Pressing something
        // against the glass rocks the lid for a moment, and that must never stop a reading.
        if energy > 0.06 {
            if shakingSince == nil { shakingSince = now }
            if let s = shakingSince, now.timeIntervalSince(s) > 0.5 { lastMove = now }
        } else { shakingSince = nil }
        return now.timeIntervalSince(lastMove) < 0.6
    }

    deinit { stop() }
}

/// The brightness setting (0 to 1, the one the brightness keys and auto-brightness change), read through
/// DisplayServices, the private framework the brightness keys use.
enum CTBrightness {
    private typealias Get = @convention(c) (UInt32, UnsafeMutablePointer<Float>) -> Int32
    private static let get: Get? = dlopen("/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices", RTLD_NOW)
        .flatMap { dlsym($0, "DisplayServicesGetBrightness") }.map { unsafeBitCast($0, to: Get.self) }
    private typealias Set = @convention(c) (UInt32, Float) -> Int32
    private static let set: Set? = dlopen("/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices", RTLD_NOW)
        .flatMap { dlsym($0, "DisplayServicesSetBrightness") }.map { unsafeBitCast($0, to: Set.self) }
    static func setting(_ display: CGDirectDisplayID) -> Double? {
        guard let get else { return nil }
        var b: Float = 0
        return get(display, &b) == 0 ? Double(b) : nil
    }
    @discardableResult static func setSetting(_ display: CGDirectDisplayID, _ value: Double) -> Bool {
        guard let set else { return false }
        return set(display, Float(max(0, min(1, value)))) == 0
    }

    /// While Detect Colors is open the brightness is held: covering the light sensor makes macOS's automatic
    /// brightness think the room went dark and dim the screen, which is the very light that lights the object. Not at
    /// full, though: at full brightness macOS leaves the screen little room for the brighter-than-white flash (an M5
    /// Pro had 1.7 to 2.9 times white at 100% against 5 to 10 at 58 to 69%), so the flash is weaker. It's held at the
    /// fixed 60%. The level they had is written down here and put back on close (or at
    /// the next launch, after a crash).
    static let savedKey = "colortouch.brightness"
    @discardableResult static func hold(_ display: CGDirectDisplayID) -> Double {
        if UserDefaults.standard.object(forKey: savedKey) == nil, let b = setting(display) { UserDefaults.standard.set(b, forKey: savedKey) }
        let own = UserDefaults.standard.object(forKey: savedKey) as? Double ?? 0.7
        _ = own
        let target = 0.6                     // mid brightness: the most room for the flash, well above the 50% it needs
        setSetting(display, target)
        return target
    }
    static func release(_ display: CGDirectDisplayID) {
        if let b = UserDefaults.standard.object(forKey: savedKey) as? Double { setSetting(display, b) }
        UserDefaults.standard.removeObject(forKey: savedKey)
    }
    static func repairAfterCrash() {
        guard UserDefaults.standard.object(forKey: savedKey) != nil, let d = NSScreen.ctBuiltIn?.ctDisplayID else { return }
        release(d)
    }
}

extension NSScreen {
    var ctDisplayID: CGDirectDisplayID? { (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value }
    /// The MacBook's own screen, where the sensor is (an external display can't light the object).
    var ctIsBuiltIn: Bool { ctDisplayID.map { CGDisplayIsBuiltin($0) != 0 } ?? false }
    static var ctBuiltIn: NSScreen? { screens.first { $0.ctIsBuiltIn } }
}
