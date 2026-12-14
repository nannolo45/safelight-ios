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

fragment main0_out main0(main0_in in [[stage_in]], constant int& uR [[buffer(0)]], constant float2& uStep [[buffer(1)]], texture2d<float> uSrc [[texture(0)]], sampler uSrcSmplr [[sampler(0)]])
{
    main0_out out = {};
    float acc = 0.0;
    for (int k = -8; k <= 8; k++)
    {
        if ((k < (-uR)) || (k > uR))
        {
            continue;
        }
        acc += uSrc.sample(uSrcSmplr, (in.vRaw + (uStep * float(k)))).x;
    }
    out.fragColor = float4(acc / float((2 * uR) + 1), 0.0, 0.0, 1.0);
    return out;
}

