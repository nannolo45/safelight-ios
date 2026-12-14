#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct main0_out
{
    float2 vRaw [[user(locn0)]];
    float4 gl_Position [[position]];
};

struct main0_in
{
    float2 aPos [[attribute(0)]];
    float2 aTex [[attribute(1)]];
};

vertex main0_out main0(main0_in in [[stage_in]])
{
    main0_out out = {};
    out.gl_Position = float4(in.aPos, 0.0, 1.0);
    out.vRaw = in.aTex;
    return out;
}

