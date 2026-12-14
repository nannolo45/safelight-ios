#pragma clang diagnostic ignored "-Wmissing-prototypes"
#pragma clang diagnostic ignored "-Wmissing-braces"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

template<typename T, size_t Num>
struct spvUnsafeArray
{
    T elements[Num ? Num : 1];
    
    thread T& operator [] (size_t pos) thread
    {
        return elements[pos];
    }
    constexpr const thread T& operator [] (size_t pos) const thread
    {
        return elements[pos];
    }
    
    device T& operator [] (size_t pos) device
    {
        return elements[pos];
    }
    constexpr const device T& operator [] (size_t pos) const device
    {
        return elements[pos];
    }
    
    constexpr const constant T& operator [] (size_t pos) const constant
    {
        return elements[pos];
    }
    
    threadgroup T& operator [] (size_t pos) threadgroup
    {
        return elements[pos];
    }
    constexpr const threadgroup T& operator [] (size_t pos) const threadgroup
    {
        return elements[pos];
    }
};

struct main0_out
{
    float4 fragColor [[color(0)]];
};

struct main0_in
{
    float2 vRaw [[user(locn0)]];
};

static inline __attribute__((always_inline))
float3 camSrgb(thread const float3& c, thread const int& uDecOn, texture2d<float> uDec, sampler uDecSmplr)
{
    if (uDecOn == 0)
    {
        return c;
    }
    float3 u = ((c * 255.0) + float3(0.5)) / float3(256.0);
    return float3(uDec.sample(uDecSmplr, float2(u.x, 0.5)).x, uDec.sample(uDecSmplr, float2(u.y, 0.5)).y, uDec.sample(uDecSmplr, float2(u.z, 0.5)).z);
}

static inline __attribute__((always_inline))
float3 dec(thread const float3& c)
{
    return mix(c / float3(12.9200000762939453125), pow((c + float3(0.054999999701976776123046875)) / float3(1.05499994754791259765625), float3(2.400000095367431640625)), step(float3(0.040449999272823333740234375), c));
}

static inline __attribute__((always_inline))
float3 camLin(thread const float3& c, thread const int& uDecOn, texture2d<float> uDec, sampler uDecSmplr)
{
    float3 param = c;
    float3 param_1 = camSrgb(param, uDecOn, uDec, uDecSmplr);
    return dec(param_1);
}

static inline __attribute__((always_inline))
float3 rgbAt(thread const float2& p, thread float& peak, thread const int& uDecOn, texture2d<float> uDec, sampler uDecSmplr, texture2d<float> uCam, sampler uCamSmplr, thread const float4x4& uTexMatrix, thread const spvUnsafeArray<float, 17>& uCalCurve, thread const float3x3& uCal)
{
    float3 raw = fast::clamp(uCam.sample(uCamSmplr, (uTexMatrix * float4(p, 0.0, 1.0)).xy).xyz, float3(0.0), float3(1.0));
    peak = fast::max(peak, fast::max(raw.x, fast::max(raw.y, raw.z)));
    float3 param = raw;
    float3 c = camSrgb(param, uDecOn, uDec, uDecSmplr);
    float xi = fast::clamp(dot(c, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 0.0, 1.0) * 16.0;
    int i0 = min(int(xi), 15);
    float cg = mix(uCalCurve[i0], uCalCurve[i0 + 1], xi - float(i0));
    float3 param_1 = raw;
    return fast::max(uCal * (camLin(param_1, uDecOn, uDec, uDecSmplr) * cg), float3(0.0));
}

fragment main0_out main0(main0_in in [[stage_in]], constant int& uDecOn [[buffer(0)]], constant float4x4& uTexMatrix [[buffer(1)]], constant spvUnsafeArray<float, 17>& uCalCurve [[buffer(2)]], constant float3x3& uCal [[buffer(19)]], constant float2& uCell [[buffer(20)]], texture2d<float> uDec [[texture(0)]], texture2d<float> uCam [[texture(1)]], sampler uDecSmplr [[sampler(0)]], sampler uCamSmplr [[sampler(1)]])
{
    main0_out out = {};
    float peak = 0.0;
    float2 param = in.vRaw + float2(-uCell.x, -uCell.y);
    float3 _206 = rgbAt(param, peak, uDecOn, uDec, uDecSmplr, uCam, uCamSmplr, uTexMatrix, uCalCurve, uCal);
    float2 param_1 = in.vRaw + float2(uCell.x, -uCell.y);
    float3 _216 = rgbAt(param_1, peak, uDecOn, uDec, uDecSmplr, uCam, uCamSmplr, uTexMatrix, uCalCurve, uCal);
    float2 param_2 = in.vRaw + float2(-uCell.x, uCell.y);
    float3 _227 = rgbAt(param_2, peak, uDecOn, uDec, uDecSmplr, uCam, uCamSmplr, uTexMatrix, uCalCurve, uCal);
    float2 param_3 = in.vRaw + float2(uCell.x, uCell.y);
    float3 _237 = rgbAt(param_3, peak, uDecOn, uDec, uDecSmplr, uCam, uCamSmplr, uTexMatrix, uCalCurve, uCal);
    float3 l = (((_206 + _216) + _227) + _237) * 0.25;
    l = fast::clamp(l, float3(0.0), float3(1.0));
    float3 e = mix(l * 12.9200000762939453125, (pow(l, float3(0.4166666567325592041015625)) * 1.05499994754791259765625) - float3(0.054999999701976776123046875), step(float3(0.003130800090730190277099609375), l));
    out.fragColor = float4(e, peak);
    return out;
}

