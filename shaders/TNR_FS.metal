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

static inline __attribute__((always_inline))
float3 prv(thread const float2& p, texture2d<float> uPrev, sampler uPrevSmplr)
{
    return uPrev.sample(uPrevSmplr, p).xyz;
}

fragment main0_out main0(main0_in in [[stage_in]], constant int& uMotion [[buffer(2)]], constant float4x4& uTexMatrix [[buffer(0)]], constant float& uK [[buffer(1)]], constant float2& uTexel [[buffer(3)]], texture2d<float> uCam [[texture(0)]], texture2d<float> uPrev [[texture(1)]], sampler uCamSmplr [[sampler(0)]], sampler uPrevSmplr [[sampler(1)]])
{
    main0_out out = {};
    float2 param = in.vRaw;
    float3 c = cur(param, uCam, uCamSmplr, uTexMatrix);
    if (uK <= 0.0)
    {
        out.fragColor = float4(c, 1.0);
        return out;
    }
    float2 param_1 = in.vRaw;
    float3 p = prv(param_1, uPrev, uPrevSmplr);
    if (uMotion == 1)
    {
        out.fragColor = float4(mix(c, p, float3(uK)), 1.0);
        return out;
    }
    float2 dx = float2(uTexel.x * 1.5, 0.0);
    float2 dy = float2(0.0, uTexel.y * 1.5);
    float2 param_2 = in.vRaw + dx;
    float2 param_3 = in.vRaw - dx;
    float2 param_4 = in.vRaw + dy;
    float2 param_5 = in.vRaw - dy;
    float3 cm = ((((c + cur(param_2, uCam, uCamSmplr, uTexMatrix)) + cur(param_3, uCam, uCamSmplr, uTexMatrix)) + cur(param_4, uCam, uCamSmplr, uTexMatrix)) + cur(param_5, uCam, uCamSmplr, uTexMatrix)) * 0.20000000298023223876953125;
    float2 param_6 = in.vRaw + dx;
    float2 param_7 = in.vRaw - dx;
    float2 param_8 = in.vRaw + dy;
    float2 param_9 = in.vRaw - dy;
    float3 pm = ((((p + prv(param_6, uPrev, uPrevSmplr)) + prv(param_7, uPrev, uPrevSmplr)) + prv(param_8, uPrev, uPrevSmplr)) + prv(param_9, uPrev, uPrevSmplr)) * 0.20000000298023223876953125;
    float3 d = abs(cm - pm);
    float m = fast::max(d.x, fast::max(d.y, d.z));
    float k = uK * (1.0 - smoothstep(0.014999999664723873138427734375, 0.0500000007450580596923828125, m));
    out.fragColor = float4(mix(c, p, float3(k)), 1.0);
    return out;
}

