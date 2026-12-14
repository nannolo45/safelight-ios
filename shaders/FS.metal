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
float3 camRaw(thread const float2& p, thread const int& uTnr, texture2d<float> uAcc, sampler uAccSmplr, texture2d<float> uCam, sampler uCamSmplr, thread const float4x4& uTexMatrix)
{
    if (uTnr == 1)
    {
        return fast::clamp(uAcc.sample(uAccSmplr, p).xyz, float3(0.0), float3(1.0));
    }
    return fast::clamp(uCam.sample(uCamSmplr, (uTexMatrix * float4(p, 0.0, 1.0)).xy).xyz, float3(0.0), float3(1.0));
}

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
float3 cam(thread const float2& p, thread const int& uDecOn, texture2d<float> uDec, sampler uDecSmplr, thread const int& uTnr, texture2d<float> uAcc, sampler uAccSmplr, texture2d<float> uCam, sampler uCamSmplr, thread const float4x4& uTexMatrix)
{
    float2 param = p;
    float3 param_1 = camRaw(param, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix);
    return camSrgb(param_1, uDecOn, uDec, uDecSmplr);
}

static inline __attribute__((always_inline))
float camLuma(thread const float2& p, thread const int& uDecOn, texture2d<float> uDec, sampler uDecSmplr, thread const int& uTnr, texture2d<float> uAcc, sampler uAccSmplr, texture2d<float> uCam, sampler uCamSmplr, thread const float4x4& uTexMatrix)
{
    float2 param = p;
    return dot(cam(param, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
}

static inline __attribute__((always_inline))
float3 aids(thread float3& o, thread float4& gl_FragCoord, thread const int& uDecOn, texture2d<float> uDec, sampler uDecSmplr, thread const int& uTnr, texture2d<float> uAcc, sampler uAccSmplr, texture2d<float> uCam, sampler uCamSmplr, thread const float4x4& uTexMatrix, thread const int& uPeak, thread float2& vRaw, thread const float2& uTexel, thread const int& uClip)
{
    if (uPeak == 1)
    {
        float2 param = vRaw + float2(-uTexel.x, -uTexel.y);
        float tl = camLuma(param, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix);
        float2 param_1 = vRaw + float2(0.0, -uTexel.y);
        float tc = camLuma(param_1, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix);
        float2 param_2 = vRaw + float2(uTexel.x, -uTexel.y);
        float tr = camLuma(param_2, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix);
        float2 param_3 = vRaw + float2(-uTexel.x, 0.0);
        float ml = camLuma(param_3, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix);
        float2 param_4 = vRaw + float2(uTexel.x, 0.0);
        float mr = camLuma(param_4, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix);
        float2 param_5 = vRaw + float2(-uTexel.x, uTexel.y);
        float bl = camLuma(param_5, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix);
        float2 param_6 = vRaw + float2(0.0, uTexel.y);
        float bc = camLuma(param_6, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix);
        float2 param_7 = vRaw + float2(uTexel.x, uTexel.y);
        float br = camLuma(param_7, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix);
        float sx = ((tr + (2.0 * mr)) + br) - ((tl + (2.0 * ml)) + bl);
        float sy = ((bl + (2.0 * bc)) + br) - ((tl + (2.0 * tc)) + tr);
        float edge = smoothstep(0.25, 0.3499999940395355224609375, sqrt((sx * sx) + (sy * sy)));
        o = mix(o, float3(1.0, 0.231000006198883056640625, 0.4199999868869781494140625), float3(edge));
    }
    bool _882 = uClip == 1;
    bool _895;
    if (_882)
    {
        _895 = fast::max(o.x, fast::max(o.y, o.z)) >= 0.980000019073486328125;
    }
    else
    {
        _895 = _882;
    }
    if (_895)
    {
        float stripe = mod(floor((gl_FragCoord.x + gl_FragCoord.y) / 6.0), 2.0);
        o = float3(mix(0.039999999105930328369140625, 0.959999978542327880859375, stripe));
    }
    return o;
}

static inline __attribute__((always_inline))
uint dhash(thread const uint2& p, thread const uint& ch)
{
    uint h = ((p.x * 1664525u) + (p.y * 1013904223u)) + (ch * 2654435761u);
    h ^= (h >> 16u);
    h *= 2246822519u;
    h ^= (h >> 13u);
    h *= 3266489917u;
    h ^= (h >> 16u);
    return h;
}

static inline __attribute__((always_inline))
float tri(thread const uint2& p, thread const uint& ch)
{
    uint2 param = p;
    uint param_1 = ch;
    uint h = dhash(param, param_1);
    return ((float(h & 65535u) / 65536.0) + (float(h >> 16u) / 65536.0)) - 1.0;
}

static inline __attribute__((always_inline))
float3 inDither(thread const float3& c, thread float4& gl_FragCoord, thread const int& uNoDither)
{
    if (uNoDither == 1)
    {
        return c;
    }
    uint2 p = uint2(gl_FragCoord.xy) + uint2(7u, 3u);
    uint2 param = p;
    uint param_1 = 3u;
    uint2 param_2 = p;
    uint param_3 = 4u;
    uint2 param_4 = p;
    uint param_5 = 5u;
    return fast::clamp(c + (float3(tri(param, param_1), tri(param_2, param_3), tri(param_4, param_5)) * 0.0039215688593685626983642578125), float3(0.0), float3(1.0));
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
float3 hl(thread const float3& x)
{
    float m = fast::max(x.x, fast::max(x.y, x.z));
    if (m <= 0.60000002384185791015625)
    {
        return x;
    }
    float t = fast::clamp((m - 0.85000002384185791015625) / 0.1500000059604644775390625, 0.0, 1.0);
    float w = (t * t) * (3.0 - (2.0 * t));
    float d = m - 0.60000002384185791015625;
    return mix(x, float3(m), float3(w * w)) * ((m + ((6.25 * d) * d)) / m);
}

static inline __attribute__((always_inline))
float3 lutIn(thread const float3& l)
{
    float3 lg = fast::clamp((log2(fast::max(l, float3(0.002812500111758708953857421875)) / float3(0.180000007152557373046875)) + float3(7.0)) / float3(13.0), float3(0.0), float3(1.0));
    float3 toe = (fast::max(l, float3(0.0)) / float3(0.002812500111758708953857421875)) / float3(13.0);
    return mix(toe, lg, step(float3(0.002812500111758708953857421875), l));
}

static inline __attribute__((always_inline))
float3 printOf(thread const float3& d, texture3d<float> uLut2, sampler uLut2Smplr, thread const float& uN)
{
    return uLut2.sample(uLut2Smplr, (((fast::clamp(d, float3(0.0), float3(1.0)) * (uN - 1.0)) + float3(0.5)) / float3(uN))).xyz;
}

static inline __attribute__((always_inline))
float hash(thread float2& p, thread const float& uSeed)
{
    p = fract((p * float2(443.897003173828125, 441.423004150390625)) + float2(uSeed));
    p += float2(dot(p, p.yx + float2(19.1900005340576171875)));
    return fract((p.x + p.y) * p.x);
}

static inline __attribute__((always_inline))
float vnoise(thread const float2& p, thread const float& s, thread const float& uSeed)
{
    float2 i = floor(p);
    float2 t = fract(p);
    float2 param = i + float2(s);
    float _619 = hash(param, uSeed);
    float a = _619;
    float2 param_1 = (i + float2(1.0, 0.0)) + float2(s);
    float _628 = hash(param_1, uSeed);
    float b = _628;
    float2 param_2 = (i + float2(0.0, 1.0)) + float2(s);
    float _637 = hash(param_2, uSeed);
    float c = _637;
    float2 param_3 = (i + float2(1.0)) + float2(s);
    float _646 = hash(param_3, uSeed);
    float d = _646;
    return mix(mix(a, b, t.x), mix(c, d, t.x), t.y) - 0.5;
}

static inline __attribute__((always_inline))
float3 filmGrain(thread const float3& d, thread float4& gl_FragCoord, thread const float& uSeed, texture3d<float> uLut2, sampler uLut2Smplr, thread const float& uN, thread const float& uGrain, thread const float& uGrainCell)
{
    float3 param = d;
    float y0 = dot(printOf(param, uLut2, uLut2Smplr, uN), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
    float3 param_1 = d + float3(0.00999999977648258209228515625);
    float y1 = dot(printOf(param_1, uLut2, uLut2Smplr, uN), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
    float slope = fast::max(abs(y1 - y0) / 0.00999999977648258209228515625, 0.5);
    float sig = (uGrain / slope) / 0.3265999853610992431640625;
    float2 q = floor(gl_FragCoord.xy / float2(uGrainCell));
    float2 param_2 = q;
    float _701 = hash(param_2, uSeed);
    float2 param_3 = q / float2(2.2999999523162841796875);
    float param_4 = 5.0;
    float n = (_701 - 0.5) + (0.60000002384185791015625 * vnoise(param_3, param_4, uSeed));
    float2 param_5 = q + float2(17.0);
    float _719 = hash(param_5, uSeed);
    float2 param_6 = q + float2(41.0);
    float _725 = hash(param_6, uSeed);
    float2 param_7 = q + float2(73.0);
    float _731 = hash(param_7, uSeed);
    float3 c = float3(_719, _725, _731) - float3(0.5);
    return d + ((float3(n) + (c * 0.3499999940395355224609375)) * sig);
}

static inline __attribute__((always_inline))
float3 contrastFn(thread float3& v, thread const float& k)
{
    v = fast::clamp(v, float3(0.0), float3(1.0));
    if (k > 0.0)
    {
        float3 s = (v * v) * (float3(3.0) - (v * 2.0));
        return v + ((s - v) * k);
    }
    float3 inv = float3(0.5) - sin(asin(float3(1.0) - (v * 2.0)) / float3(3.0));
    return v + ((inv - v) * (-k));
}

static inline __attribute__((always_inline))
float hueOf(thread const float3& c)
{
    float mx = fast::max(c.x, fast::max(c.y, c.z));
    float mn = fast::min(c.x, fast::min(c.y, c.z));
    float d = mx - mn;
    if (d < 9.9999997473787516355514526367188e-05)
    {
        return -1.0;
    }
    float h;
    if (mx == c.x)
    {
        h = (c.y - c.z) / d;
        if (h < 0.0)
        {
            h += 6.0;
        }
    }
    else
    {
        if (mx == c.y)
        {
            h = ((c.z - c.x) / d) + 2.0;
        }
        else
        {
            h = ((c.x - c.y) / d) + 4.0;
        }
    }
    return h * 60.0;
}

static inline __attribute__((always_inline))
float3 dither(thread const float3& o, thread float4& gl_FragCoord)
{
    uint2 p = uint2(gl_FragCoord.xy);
    uint2 param = p;
    uint param_1 = 0u;
    uint2 param_2 = p;
    uint param_3 = 1u;
    uint2 param_4 = p;
    uint param_5 = 2u;
    return o + (float3(tri(param, param_1), tri(param_2, param_3), tri(param_4, param_5)) / float3(255.0));
}

fragment main0_out main0(main0_in in [[stage_in]], constant int& uDecOn [[buffer(0)]], constant int& uNoDither [[buffer(1)]], constant int& uTnr [[buffer(2)]], constant int& uPeak [[buffer(8)]], constant int& uClip [[buffer(10)]], constant int& uShowRaw [[buffer(11)]], constant int& uBypass [[buffer(12)]], constant int& uHl [[buffer(32)]], constant int& uTwo [[buffer(42)]], constant int& uDevOn [[buffer(43)]], constant int& uMixOn [[buffer(52)]], constant int& uToneOn [[buffer(77)]], constant float4x4& uTexMatrix [[buffer(3)]], constant float& uSeed [[buffer(4)]], constant float& uN [[buffer(5)]], constant float& uGrain [[buffer(6)]], constant float& uGrainCell [[buffer(7)]], constant float2& uTexel [[buffer(9)]], constant spvUnsafeArray<float, 17>& uCalCurve [[buffer(13)]], constant float& uDarkT [[buffer(30)]], constant float& uClipN [[buffer(31)]], constant float3x3& uCal [[buffer(33)]], constant float3& uFloor [[buffer(34)]], constant float3& uWb [[buffer(35)]], constant float4& uGnd [[buffer(36)]], constant float3& uGndC [[buffer(37)]], constant float& uHal [[buffer(38)]], constant float& uComp [[buffer(39)]], constant float& uGain [[buffer(40)]], constant float& uPushLog [[buffer(41)]], constant float3& uFog [[buffer(44)]], constant float4& uDev [[buffer(45)]], constant float2& uProtect [[buffer(46)]], constant float& uContrast [[buffer(47)]], constant float2& uCurve [[buffer(48)]], constant float& uFade [[buffer(49)]], constant float& uSat [[buffer(50)]], constant float& uVib [[buffer(51)]], constant spvUnsafeArray<float, 12>& uMix [[buffer(53)]], constant spvUnsafeArray<float, 12>& uMixHue [[buffer(65)]], constant float& uToneBal [[buffer(78)]], constant float3& uToneS [[buffer(79)]], constant float3& uToneH [[buffer(80)]], constant float& uVig [[buffer(81)]], constant float2& uSize [[buffer(82)]], constant float& uSharp [[buffer(83)]], constant float2& uSharpStep [[buffer(84)]], constant float& uStrength [[buffer(85)]], texture2d<float> uDec [[texture(0)]], texture2d<float> uAcc [[texture(1)]], texture2d<float> uCam [[texture(2)]], texture3d<float> uLut2 [[texture(3)]], texture2d<float> uHalo [[texture(4)]], texture3d<float> uLut [[texture(5)]], sampler uDecSmplr [[sampler(0)]], sampler uAccSmplr [[sampler(1)]], sampler uCamSmplr [[sampler(2)]], sampler uLut2Smplr [[sampler(3)]], sampler uHaloSmplr [[sampler(4)]], sampler uLutSmplr [[sampler(5)]], float4 gl_FragCoord [[position]])
{
    main0_out out = {};
    float2 param = in.vRaw;
    float3 raw = camRaw(param, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix);
    float3 param_1 = raw;
    float3 c = camSrgb(param_1, uDecOn, uDec, uDecSmplr);
    if (uShowRaw == 1)
    {
        out.fragColor = float4(raw, 1.0);
        return out;
    }
    if (uBypass == 1)
    {
        float3 param_2 = c;
        float3 _944 = aids(param_2, gl_FragCoord, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix, uPeak, in.vRaw, uTexel, uClip);
        out.fragColor = float4(_944, 1.0);
        return out;
    }
    float xi = fast::clamp(dot(c, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 0.0, 1.0) * 16.0;
    int i0 = min(int(xi), 15);
    float cg = mix(uCalCurve[i0], uCalCurve[i0 + 1], xi - float(i0));
    float3 param_3 = raw;
    float3 param_4 = inDither(param_3, gl_FragCoord, uNoDither);
    float3 cl = camLin(param_4, uDecOn, uDec, uDecSmplr);
    if (uDarkT > 0.0)
    {
        float yd = dot(cl, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
        cl = mix(float3(yd), cl, float3(smoothstep(0.25 * uDarkT, uDarkT, yd)));
    }
    float3 param_5 = raw;
    float3 c0 = camLin(param_5, uDecOn, uDec, uDecSmplr);
    float cw = smoothstep(0.89999997615814208984375, 1.0, fast::max(c0.x, fast::max(c0.y, c0.z))) * uClipN;
    if (uHl == 1)
    {
        float3 param_6 = cl;
        cl = hl(param_6);
    }
    float3 lin = fast::max((uCal * (cl * cg)) - uFloor, float3(0.0)) * mix(uWb, float3(dot(uWb, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875))), float3(cw));
    if (uGnd.z > 0.0)
    {
        float gd = (((in.vRaw.x - uGndC.x) * uGndC.z) * uGnd.x) + (((1.0 - in.vRaw.y) - uGndC.y) * uGnd.y);
        lin *= exp2((-uGnd.z) * smoothstep(-uGnd.w, uGnd.w, gd));
    }
    if (uHal > 0.001000000047497451305389404296875)
    {
        float h = uHalo.sample(uHaloSmplr, in.vRaw).x * 4.0;
        lin += (float3(1.0, 0.300000011920928955078125, 0.100000001490116119384765625) * (uHal * h));
    }
    if (uComp > 0.0)
    {
        lin *= exp2(uComp);
        float cu = log2(fast::max(dot(lin, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999999747524270787835121154785e-07));
        float ctop = (-1.23446524143218994140625) + uComp;
        float cwid = fast::max(2.5, 2.0 * uComp);
        lin *= exp2((-uComp) * smoothstep(ctop - cwid, ctop, cu));
    }
    float3 param_7 = lin * uGain;
    float3 e = lutIn(param_7);
    if ((uPushLog != 1.0) && (uTwo == 0))
    {
        e = fast::clamp(float3(0.53846156597137451171875) + ((e - float3(0.53846156597137451171875)) * uPushLog), float3(0.0), float3(1.0));
    }
    float3 f = uLut.sample(uLutSmplr, (((e * (uN - 1.0)) + float3(0.5)) / float3(uN))).xyz;
    if (uTwo == 1)
    {
        if (uDevOn == 1)
        {
            f = fast::clamp((uFog + ((f - uFog) * uDev.x)) + uDev.yzw, float3(0.0), float3(1.0));
        }
        if (uGrain > 0.0005000000237487256526947021484375)
        {
            float3 param_8 = f;
            f = filmGrain(param_8, gl_FragCoord, uSeed, uLut2, uLut2Smplr, uN, uGrain, uGrainCell);
        }
        float3 param_9 = f;
        f = printOf(param_9, uLut2, uLut2Smplr, uN);
    }
    if (uProtect.x != 0.0)
    {
        f = fast::clamp(f, float3(0.0), float3(1.0));
        float3 pt = fast::clamp((f - float3(uProtect.y)) / float3(1.0 - uProtect.y), float3(0.0), float3(1.0));
        pt = float3(uProtect.y) + (((pt * (1.0 - uProtect.y)) * (1.0 + uProtect.x)) / (float3(1.0) + (pt * uProtect.x)));
        f = mix(f, pt, step(float3(uProtect.y), f));
    }
    if (uContrast != 0.0)
    {
        float3 param_10 = f;
        float param_11 = uContrast;
        float3 _1293 = contrastFn(param_10, param_11);
        f = _1293;
    }
    if (any(uCurve != float2(0.0)))
    {
        float3 u = float3(1.0) - f;
        f = fast::clamp((f + ((((f * uCurve.x) * u) * u) * u)) + ((((f * uCurve.y) * f) * f) * u), float3(0.0), float3(1.0));
    }
    if (uFade > 0.0)
    {
        f = float3(uFade) + (fast::clamp(f, float3(0.0), float3(1.0)) * (1.0 - uFade));
    }
    if (uSat != 1.0)
    {
        float fy = dot(f, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
        f = fast::clamp(float3(fy) + ((f - float3(fy)) * uSat), float3(0.0), float3(1.0));
    }
    if (uVib != 0.0)
    {
        float vc = fast::clamp(fast::max(f.x, fast::max(f.y, f.z)) - fast::min(f.x, fast::min(f.y, f.z)), 0.0, 1.0);
        float vy = dot(f, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
        f = fast::clamp(float3(vy) + ((f - float3(vy)) * (1.0 + ((uVib * (1.0 - vc)) * (1.0 - vc)))), float3(0.0), float3(1.0));
    }
    if (uMixOn == 1)
    {
        float3 param_12 = f;
        float hu = hueOf(param_12);
        if (hu >= 0.0)
        {
            float p = hu / 30.0;
            int m0 = int(p) % 12;
            int m1 = (m0 + 1) % 12;
            float t = fract(p);
            float mxK = 1.0 + (((uMix[m0] * (1.0 - t)) + (uMix[m1] * t)) * 0.60000002384185791015625);
            float mxAng = ((uMixHue[m0] * (1.0 - t)) + (uMixHue[m1] * t)) * 0.52359879016876220703125;
            float mxCa = cos(mxAng);
            float mxSa = sin(mxAng);
            float mxY = dot(f, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
            float mxCb = ((f.z - mxY) / 1.85559999942779541015625) * mxK;
            float mxCr = ((f.x - mxY) / 1.574800014495849609375) * mxK;
            float mxR = mxY + (1.574800014495849609375 * ((mxCb * mxSa) + (mxCr * mxCa)));
            float mxB = mxY + (1.85559999942779541015625 * ((mxCb * mxCa) - (mxCr * mxSa)));
            float mxG = ((mxY - (0.2125999927520751953125 * mxR)) - (0.072200000286102294921875 * mxB)) / 0.715200006961822509765625;
            f = fast::clamp(float3(mxR, mxG, mxB), float3(0.0), float3(1.0));
        }
    }
    if (uToneOn == 1)
    {
        float tnY = dot(f, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
        float tnT = fast::clamp(tnY + (uToneBal * 0.100000001490116119384765625), 0.0, 1.0);
        float tnWh = (tnT * tnT) * (3.0 - (2.0 * tnT));
        float tnWs = 1.0 - tnWh;
        float tnKs = (tnWs * uToneS.z) * 0.119999997317790985107421875;
        float tnKh = (tnWh * uToneH.z) * 0.119999997317790985107421875;
        float tnCb = (((f.z - tnY) / 1.85559999942779541015625) + (tnKs * uToneS.x)) + (tnKh * uToneH.x);
        float tnCr = (((f.x - tnY) / 1.574800014495849609375) + (tnKs * uToneS.y)) + (tnKh * uToneH.y);
        float tnR = tnY + (1.574800014495849609375 * tnCr);
        float tnB = tnY + (1.85559999942779541015625 * tnCb);
        float tnG = ((tnY - (0.2125999927520751953125 * tnR)) - (0.072200000286102294921875 * tnB)) / 0.715200006961822509765625;
        f = fast::clamp(float3(tnR, tnG, tnB), float3(0.0), float3(1.0));
    }
    if (uVig != 0.0)
    {
        float2 d = (in.vRaw - float2(0.5)) * uSize;
        float2 hc = fast::max(uSize - float2(1.0), float2(1.0)) * 0.5;
        float r2 = dot(d, d) / dot(hc, hc);
        f *= (1.0 - (((uVig * 0.60000002384185791015625) * r2) * r2));
    }
    if (uSharp > 0.0)
    {
        float yc = dot(c, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875));
        float2 param_13 = in.vRaw + float2(uSharpStep.x, 0.0);
        float2 param_14 = in.vRaw - float2(uSharpStep.x, 0.0);
        float2 param_15 = in.vRaw + float2(0.0, uSharpStep.y);
        float2 param_16 = in.vRaw - float2(0.0, uSharpStep.y);
        float yb = 0.25 * (((dot(cam(param_13, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) + dot(cam(param_14, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875))) + dot(cam(param_15, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875))) + dot(cam(param_16, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix), float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)));
        float dd = yc - yb;
        float ramp = fast::clamp((abs(dd) - 0.005900000222027301788330078125) / 0.005900000222027301788330078125, 0.0, 1.0);
        f += float3((dd * uSharp) * ramp);
    }
    if ((uGrain > 0.0005000000237487256526947021484375) && (uTwo == 0))
    {
        float y = fast::clamp(dot(f, float3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 0.0, 1.0);
        float w = (0.1500000059604644775390625 + ((3.400000095367431640625 * y) * (1.0 - y))) * uGrain;
        float2 q = floor(gl_FragCoord.xy / float2(uGrainCell));
        float2 param_17 = q;
        float _1772 = hash(param_17, uSeed);
        float n = (_1772 - 0.5) * 0.800000011920928955078125;
        float2 param_18 = q + float2(17.0);
        float _1783 = hash(param_18, uSeed);
        float2 param_19 = q + float2(41.0);
        float _1788 = hash(param_19, uSeed);
        float2 param_20 = q + float2(73.0);
        float _1793 = hash(param_20, uSeed);
        f += ((float3(n) + ((float3(_1783, _1788, _1793) - float3(0.5)) * 0.3499999940395355224609375)) * w);
    }
    float3 param_21 = mix(c, fast::clamp(f, float3(0.0), float3(1.0)), float3(uStrength));
    float3 param_22 = dither(param_21, gl_FragCoord);
    float3 _1814 = aids(param_22, gl_FragCoord, uDecOn, uDec, uDecSmplr, uTnr, uAcc, uAccSmplr, uCam, uCamSmplr, uTexMatrix, uPeak, in.vRaw, uTexel, uClip);
    out.fragColor = float4(_1814, 1.0);
    return out;
}

