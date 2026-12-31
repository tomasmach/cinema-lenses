#include "LensCore.cfi"
[[vk::binding(0, 0)]] Texture2DArray<float4> Layers;
[[vk::binding(1, 0)]] Texture2D<float4> Front;
[[vk::binding(2, 0)]] Texture2D<float4> Back;
[[vk::binding(3, 0)]] Texture2D<float4> SumBefore;
[[vk::binding(4, 0)]] Texture2D<float4> WeightBefore;
[[vk::binding(5, 0)]] SamplerState Linear;
[[vk::binding(6, 0)]] cbuffer C
{
	float4 focus0, focus1;
	float4 size;
	/// first tap, taps of this draw, taps in all, number of layers (0: march through Front and Back)
	float4 taps;
	/// lowest and highest blur radius in pixels, step
	float4 range;
	float4 metres[16];
};
struct Out { float4 sum : SV_Target0; float4 weight : SV_Target1; };

float CocPixels(float metre, float2 uv, LensParams L, LensFrame F)
{
	return LensCoc(metre, uv, L, F) * LENS_MAX_COC * F.size.y;
}

/// Light along one ray through the lens: rgb premultiplied, a is 0 when the picture does not know what the ray meets.
float4 AlongLayers(float2 pixel, float2 toPixel, float2 uv, LensParams L, LensFrame F)
{
	float3 light = 0;
	float open = 1;
	for (int i = 0; i < (int)taps.w; i++)
	{
		float4 s = Layers.SampleLevel(Linear, float3((pixel - toPixel * CocPixels(metres[i].x, uv, L, F)) / F.size, i), 0);
		light += open * s.rgb;
		open *= 1 - s.a;
	}
	return float4(light, 1);
}

float4 AlongPicture(float2 pixel, float2 toPixel, float2 uv, LensParams L, LensFrame F)
{
	int2 last = (int2)F.size - 1;
	for (float t = range.x; t <= range.y; t += range.z)
	{
		int3 at = int3(clamp((int2)floor(pixel - toPixel * t), 0, last), 0);
		float4 s = Front.Load(at);
		if (abs(CocPixels(s.a, uv, L, F) - t) <= 0.75 * range.z)
			return float4(s.rgb, 1);
		s = Back.Load(at);
		if (abs(CocPixels(s.a, uv, L, F) - t) <= 0.75 * range.z)
			return float4(s.rgb, 1);
	}
	return 0;
}

Out main(float4 place : SV_Position)
{
	LensPhoto photo = LensUnpackPhoto(LensReadCodes(focus0, focus1), float3(0.4, 6, 1));
	LensSetup setup = LensMakeSetup(photo, size.xy, photo.focus.metres);
	LensFrame F = setup.frame;
	float2 pixel = place.xy + size.zw, uv = pixel / F.size;
	LensParams L = LensSqueezedAt(uv, setup.lens, F);
	LensPupilShape S = LensPupilAt(LensField(uv, F), L, F);
	Out O;
	O.sum = SumBefore.Load(int3(place.xy, 0));
	O.weight = WeightBefore.Load(int3(place.xy, 0));
	float far = max(CocPixels(100000, uv, L, F), 1);
	for (int i = (int)taps.x; i < (int)(taps.x + taps.y); i++)
	{
		float2 dir;
		sincos(i * LENS_GOLDEN_ANGLE, dir.y, dir.x);
		float2 p = dir * 1.12 * sqrt((i + 0.5) / taps.z) * float2(1, S.stretch);
		float3 w = LensPupil(p, 1, 0.75 / far, LensAxial(far / (LENS_MAX_COC * F.size.y), L), S, L, L.frontStop.x > 0, false);
		if (all(w <= 0))
			continue;
		float2 toPixel = (S.radial * p.x + S.tangent * p.y) * float2(1 / L.squeeze, 1);
		float4 s = taps.w > 0 ? AlongLayers(pixel, toPixel, uv, L, F) : AlongPicture(pixel, toPixel, uv, L, F);
		O.sum += float4(s.rgb * w, 0);
		O.weight += float4(s.a * w, 0);
	}
	return O;
}
