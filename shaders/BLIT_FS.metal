#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

// Implementation of the GLSL mod() function, which is slightly different than Metal fmod()
template<typename Tx, typename Ty>
inline Tx mod(Tx x, Ty y)
{
    return x - y * floor(x / y);
}

struct main0_out
{
    float4 fragColor [[color(0)]];
};

struct main0_in
{
    float2 vRaw [[user(locn0)]];
};

static inline __attribute__((always_inline))
float lum(thread const float2& p, texture2d<float> uTex, sampler uTexSmplr)
{
    return dot(uTex.sample(uTexSmplr, p).xyz, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
}

fragment main0_out main0(main0_in in [[stage_in]], constant int& uPeak [[buffer(0)]], constant int& uClip [[buffer(2)]], constant float2& uTexel [[buffer(1)]], texture2d<float> uTex [[texture(0)]], sampler uTexSmplr [[sampler(0)]], float4 gl_FragCoord [[position]])
{
    main0_out out = {};
    float3 o = uTex.sample(uTexSmplr, in.vRaw).xyz;
    if (uPeak == 1)
    {
        float2 param = in.vRaw + float2(uTexel.x, -uTexel.y);
        float2 param_1 = in.vRaw + float2(uTexel.x, 0.0);
        float2 param_2 = in.vRaw + uTexel;
        float2 param_3 = in.vRaw - uTexel;
        float2 param_4 = in.vRaw - float2(uTexel.x, 0.0);
        float2 param_5 = in.vRaw + float2(-uTexel.x, uTexel.y);
        float sx = ((lum(param, uTex, uTexSmplr) + (2.0 * lum(param_1, uTex, uTexSmplr))) + lum(param_2, uTex, uTexSmplr)) - ((lum(param_3, uTex, uTexSmplr) + (2.0 * lum(param_4, uTex, uTexSmplr))) + lum(param_5, uTex, uTexSmplr));
        float2 param_6 = in.vRaw + float2(-uTexel.x, uTexel.y);
        float2 param_7 = in.vRaw + float2(0.0, uTexel.y);
        float2 param_8 = in.vRaw + uTexel;
        float2 param_9 = in.vRaw - uTexel;
        float2 param_10 = in.vRaw - float2(0.0, uTexel.y);
        float2 param_11 = in.vRaw + float2(uTexel.x, -uTexel.y);
        float sy = ((lum(param_6, uTex, uTexSmplr) + (2.0 * lum(param_7, uTex, uTexSmplr))) + lum(param_8, uTex, uTexSmplr)) - ((lum(param_9, uTex, uTexSmplr) + (2.0 * lum(param_10, uTex, uTexSmplr))) + lum(param_11, uTex, uTexSmplr));
        float edge = smoothstep(0.25, 0.3499999940395355224609375, sqrt((sx * sx) + (sy * sy)));
        o = mix(o, float3(1.0, 0.231000006198883056640625, 0.4199999868869781494140625), float3(edge));
    }
    bool _182 = uClip == 1;
    bool _196;
    if (_182)
    {
        _196 = fast::max(o.x, fast::max(o.y, o.z)) >= 0.980000019073486328125;
    }
    else
    {
        _196 = _182;
    }
    if (_196)
    {
        float stripe = mod(floor((gl_FragCoord.x + gl_FragCoord.y) / 6.0), 2.0);
        o = float3(mix(0.039999999105930328369140625, 0.959999978542327880859375, stripe));
    }
    out.fragColor = float4(o, 1.0);
    return out;
}

