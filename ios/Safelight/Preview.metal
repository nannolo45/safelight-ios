#include <metal_stdlib>
using namespace metal;

struct VOut { float4 pos [[position]]; float2 uv; };

// One triangle that covers the screen.
vertex VOut previewVertex(uint vid [[vertex_id]]) {
    float2 p = float2(float((vid << 1) & 2u), float(vid & 2u));
    VOut o;
    o.pos = float4(p * 2.0 - 1.0, 0.0, 1.0);
    o.uv = float2(p.x, 1.0 - p.y);
    return o;
}

fragment float4 previewFragment(VOut in [[stage_in]],
                                texture2d<float> cam [[texture(0)]],
                                constant float2 &scale [[buffer(0)]]) {
    constexpr sampler s(filter::linear, address::clamp_to_edge);
    float2 uv = (in.uv - 0.5) * scale + 0.5;
    return float4(cam.sample(s, uv).rgb, 1.0);
}
