#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct main0_out
{
    float4 fragColor [[color(0)]];
};

struct main0_in
{
    float2 vRaw [[user(locn0)]];
};

static inline __attribute__((always_inline))
float3 cur(thread const float2& p, texture2d<float> uCam, sampler uCamSmplr, thread const float4x4& uTexMatrix)
{
    return fast::clamp(uCam.sample(uCamSmplr, (uTexMatrix * float4(p, 0.0, 1.0)).xy).xyz, float3(0.0), float3(1.0));
}

fragment main0_out main0(main0_in in [[stage_in]], constant float4x4& uTexMatrix [[buffer(0)]], constant float& uSig [[buffer(1)]], constant float2& uTexel [[buffer(2)]], constant float& uAmtY [[buffer(3)]], texture2d<float> uCam [[texture(0)]], sampler uCamSmplr [[sampler(0)]])
{
    main0_out out = {};
    float2 param = in.vRaw;
    float3 c = cur(param, uCam, uCamSmplr, uTexMatrix);
    float yc = dot(c, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
    float iy = 0.5 / (uSig * uSig);
    float ic = 0.5 / ((4.0 * uSig) * uSig);
    float wy = 0.0;
    float sy = 0.0;
    float wc = 0.0;
    float3 sc = float3(0.0);
    for (int j = -2; j <= 2; j++)
    {
        for (int i = -2; i <= 2; i++)
        {
            float2 param_1 = in.vRaw + ((float2(float(i), float(j)) * uTexel) * 1.5);
            float3 s = cur(param_1, uCam, uCamSmplr, uTexMatrix);
            float ys = dot(s, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
            float d = ys - yc;
            float r2 = float((i * i) + (j * j));
            float w1 = exp(((-r2) / 2.88000011444091796875) - ((d * d) * iy));
            float w2 = exp(((-d) * d) * ic);
            wy += w1;
            sy += (w1 * ys);
            wc += w2;
            sc += ((s - float3(ys)) * w2);
        }
    }
    float yf = mix(yc, sy / wy, uAmtY);
    out.fragColor = float4(fast::clamp(float3(yf) + (sc / float3(wc)), float3(0.0), float3(1.0)), 1.0);
    return out;
}

