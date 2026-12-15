// Color Touch: the light. Drawn with Metal in extended dynamic range, so the glow under the notch and the scan can be
// brighter than white: the screen is the lamp that lights what you hold against it.
//
// Based on nocamera by Cody Collier (https://github.com/os6/nocamera), MIT License, Copyright (c) 2026 Cody Collier.
import AppKit
import Metal
import QuartzCore

/// What one frame of the light needs. Sizes are in pixels.
struct CTLightFrame {
    var swellI = 0.0, swellR = 0.0, t = 0.0, haloI = 0.0, haloR = 0.0
    var breath = 0.0, scan = false, pourR = 0.0, rimI = 0.0, cx = 0.0, rimW = 0.0, peak = 1.0
    var bg: CTV3 = (1, 1, 1)                 // linear sRGB
    var pour: CTV3 = (1, 1, 1), pourMix = 1.0
    var mark: CTV3 = (0, 0, 0), markA = 0.0
    var floats: [Float] {
        [Float(swellI), Float(swellR), Float(t), Float(haloI), Float(haloR), Float(breath), scan ? 1 : 0,
         Float(pourR), Float(rimI), Float(cx), Float(rimW), Float(peak),
         Float(bg.0), Float(bg.1), Float(bg.2), 1, Float(pour.0), Float(pour.1), Float(pour.2), Float(pourMix),
         Float(mark.0), Float(mark.1), Float(mark.2), Float(markA)]
    }
}

final class CTLightView: NSView {
    private static let shader = """
    #include <metal_stdlib>
    using namespace metal;
    struct U { float swellI, swellR, t, haloI, haloR, breath, scan, pourR, rimI, cx, rimW, peak; float4 bg; float4 pour; float4 mark; };
    struct VO { float4 pos [[position]]; };
    vertex VO v(uint i [[vertex_id]]) { float2 q[3] = { float2(-1, -1), float2(3, -1), float2(-1, 3) }; VO o; o.pos = float4(q[i], 0, 1); return o; }
    fragment float4 f(VO in [[stage_in]], constant U& u [[buffer(0)]]) {
      if (u.scan > 0.5) { float b = u.breath * u.peak; return float4(b, b, b, 1); }
      float2 d = in.pos.xy - float2(u.cx, 0);
      float r = length(d);
      float3 col = u.bg.rgb;
      // The glow: a wide, soft band coming down from the notch, brighter than white. Wider than it is tall, so it
      // reads as light from the top edge rather than a flash at the camera.
      float2 q = float2(d.x / (u.haloR * 2.6), d.y / u.haloR);
      float hr2 = dot(q, q);
      float g = u.haloI * (exp(-hr2) + 0.18 * exp(-sqrt(hr2) / 2.2));
      // The swell, as something comes close: the same band reaching further down, past the edge of what's held
      // there. It stays off the glass right at the sensor, so its own light can't look like something being there.
      float2 q2 = float2(d.x / (u.swellR * 2.6), d.y / u.swellR);
      float s2 = dot(q2, q2);
      float reach = smoothstep(u.haloR * 0.9, u.haloR * 1.9, length(float2(d.x / 2.6, d.y)));
      g += u.swellI * (exp(-s2) + 0.18 * exp(-sqrt(s2) / 2.2)) * reach;
      // The pour: the new color spreading from the notch, with a bright rim. pour.a fades it in place instead when
      // Reduce Motion is on (the radius is then already past the corners).
      if (u.pourR > 0) {
        float th = atan2(d.y, d.x);
        float rr = u.pourR * (1 + 0.025 * sin(5 * th + 1.7 * u.t) + 0.015 * sin(9 * th - 2.3 * u.t));
        col = mix(col, u.pour.rgb, clamp((rr - r) / 1.5 + 0.5, 0.0, 1.0) * u.pour.a);
        float e = (r - rr) / u.rimW;
        g += u.rimI * exp(-e * e);
      }
      float a = clamp(g * 3.0, 0.0, 1.0);
      col = col * (1 - a) + (1 + g) * a * float3(1.0, 0.985, 0.95);
      return float4(col, 1);
    }
    """

    private let ml = CAMetalLayer()
    private let device = MTLCreateSystemDefaultDevice()
    private var queue: MTLCommandQueue?, pipe: MTLRenderPipelineState?
    var isReady: Bool { pipe != nil }

    override init(frame: NSRect) {
        super.init(frame: frame)
        ml.device = device; ml.pixelFormat = .rgba16Float; ml.wantsExtendedDynamicRangeContent = true
        ml.colorspace = CGColorSpace(name: CGColorSpace.extendedLinearSRGB)
        layer = ml; wantsLayer = true
        guard let device else { return }
        queue = device.makeCommandQueue()
        if let lib = try? device.makeLibrary(source: Self.shader, options: nil) {
            let d = MTLRenderPipelineDescriptor()
            d.vertexFunction = lib.makeFunction(name: "v"); d.fragmentFunction = lib.makeFunction(name: "f")
            d.colorAttachments[0].pixelFormat = .rgba16Float
            pipe = try? device.makeRenderPipelineState(descriptor: d)
        }
    }
    required init?(coder: NSCoder) { fatalError("not used") }
    override func makeBackingLayer() -> CALayer { ml }

    func render(_ frame: CTLightFrame) {
        guard let pipe, let queue else { return }
        let s = window?.backingScaleFactor ?? 2
        ml.contentsScale = s
        let size = CGSize(width: bounds.width * s, height: bounds.height * s)
        if ml.drawableSize != size { ml.drawableSize = size }
        guard let dr = ml.nextDrawable(), let cb = queue.makeCommandBuffer() else { return }
        let rp = MTLRenderPassDescriptor()
        rp.colorAttachments[0].texture = dr.texture; rp.colorAttachments[0].loadAction = .clear; rp.colorAttachments[0].storeAction = .store
        guard let enc = cb.makeRenderCommandEncoder(descriptor: rp) else { return }
        var u = frame.floats
        enc.setRenderPipelineState(pipe); enc.setFragmentBytes(&u, length: u.count * 4, index: 0)
        enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3); enc.endEncoding()
        cb.present(dr); cb.commit()
    }
}
