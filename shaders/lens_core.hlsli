#ifndef LENS_CORE_HLSLI
#define LENS_CORE_HLSLI

static const float LENS_PI = 3.14159265;
static const float LENS_GOLDEN_ANGLE = 2.39996323;

/// Alpha of far layer texels that are in focus: too small to enter the blur, enough to carry their colour behind
/// blurred foreground objects.
static const float LENS_IN_FOCUS = 0.001;
/// The same for foreground just in front of the focus plane: it hides the background and is itself hidden by closer objects.
static const float LENS_JUST_IN_FRONT = 0.0005;

/// Foreground blurred less than this fraction of the image height counts as just in front of the focus plane.
static const float LENS_BARELY_NEAR = 0.012;

/// Largest blur radius, as a fraction of the image height.
static const float LENS_MAX_COC = 0.08;

/// Everything the photographer sets about flares, already combined with the chosen look. Every element reads its settings
/// here. Ranges and steps are in CONTROLS.md.
struct LensFlareSettings
{
	/// Row of the look tables: 0 follows the lens, 1 subtle Arcana, 2 Star Trek, 3 warm candles, 4 old glass, 5 science fiction.
	uint look;
	/// All elements together, 0 to 2. 1 is normal, 0 off.
	float strength;
	/// Length of the streaks, 0 to 2, 1 is normal.
	float length_;
	/// Of the streaks: 0 crisp, 0.5 normal, 1 very soft.
	float softness;
	/// 0 to 1. 0.5 is normal, 0.2 more lets lamps in that are one stop darker.
	float sensitivity;
	/// Main streak, 0 to 2, 0 off.
	float streak;
	/// Factor for the thickness of all streaks, 0.4 to 2.5.
	float streakSize;
	/// Secondary streaks, 0 to 2, 0 off.
	float side;
	/// Ghosts and rings, 0 to 2, 0 off.
	float ghosts;
	/// Row of LENS_CHAIN_SETS.
	uint ghostSet;
	/// 0 plain discs and closed rings (a very large one stays an arc), 1 the chain as it was designed, 2 with random places, sizes and light.
	float variation;
	/// Factor for the size of the ghosts, 0.5 to 2.
	float ghostSize;
	/// Contour of the ghosts: 0 none, 0.5 as designed, 1 crisp.
	float ghostSharp;
	/// 0 in focus, 1 far out of focus: larger and fainter.
	float ghostBlur;
	/// Star burst, glow, haze and veil, 0 to 2, 0 off.
	float glow;
	/// Slider of the halation, 0 to 2; LensParams.glow already contains it.
	float halation;
	/// -1 pulls the ghosts to the centre, 1 spreads them.
	float ghostShift;
	/// Flashlight held outside or inside the frame, 0 to 2, 0 off.
	float torch;
	/// Its place in halves of the frame from the centre, y down: 1 is the edge, up to 1.5.
	float2 torchPlace;
	float3 torchColor;
	/// Colour of the coating, brightest channel at 1. a is the share of it, the rest keeps the colour of the lamp.
	float4 coating;
	/// Second colour, for the secondary streaks.
	float3 accent;
	/// How far the streaks and ghosts sit from the place the lamp gives them, in halves of the frame, y down.
	float2 shift;
	/// Direction of the streaks as cosine and sine, clockwise from horizontal. (1, 0) is an upright lens.
	float2 streakAxis;
	/// How much of the coating the flares of the flashlight keep: 1, or less when a colour was chosen for it.
	float torchCoating;
	/// Light of the flares under the exposure of the photo mode, 1 at its neutral position.
	float exposed;
};

/// Controls of a lens. Ranges, steps and defaults are in CONTROLS.md.
struct LensParams
{
	float shape;
	float blades;
	float curvature;
	float rotation;
	float squeeze;
	/// Cut of the discs towards the edge, up to what the lens itself does.
	float swirl;
	/// What the slider adds beyond the lens itself: discs drawn out along the circle around the centre, 0 to 1.
	float twist;
	/// How much taller a squeeze beyond every real lens makes the discs, so that narrower ones do not look less blurred.
	float taller;
	float clipShape;
	float edge;
	float fringe;
	float fieldCurve;
	float highlight;
	float flareGain;
	float flareLength;
	float flareThickness;
	float flareColor;
	float flareVariant;
	/// The distortion the full-screen pass will apply later.
	float4 distortion;
	/// Front aperture that cuts the discs: radius, width over height, and how far it moves per picture height off the axis,
	/// horizontally and vertically. Lengths are in disc heights at full aperture; radius 0 selects the swirl model instead.
	float4 frontStop;
	/// Opening relative to full aperture: 1 wide open, smaller when stopped down.
	float opening;
	/// Row of the flare tables, 0 for the 32 mm Arcana.
	uint flareLens;
	/// Lighter hairline around the discs, rings inside them, light that leans to one side off the axis, and how much
	/// narrower the discs get at the side of a 16:9 frame.
	float4 disc;
	/// Glow around strong light, 1 for old glass without modern coating.
	float glow;
	/// Discs behind the focus flatten along the circle around the centre and those in front of it point at the centre, more
	/// the less they are blurred; 0 selects a fixed stretch instead.
	float astigmatism;
	/// Softness of what is in focus, at full aperture.
	float softness;
	/// Squared distance from the axis from where the discs of an astigmatic lens keep their shape.
	float imageCircle;
	LensFlareSettings flare;
};

/// Manual distance in metres, or 0 for autofocus at a point of the finished picture. scale shifts the autofocus result.
struct LensFocus
{
	float metres;
	float2 point_;
	float scale;
	/// Nearest distance the autofocus reaches, in metres.
	float nearest;
};

/// Controls of the full-screen pass after tone mapping.
struct LensScreen
{
	bool isActive;
	bool isMoving;
	/// Played instead of photographed: only vignette and tone.
	bool isGame;
	float4 distortion;
	float chroma;
	float chromaAxis;
	float edgeSoft;
	float vignette;
	/// Squared distance from the axis from where the picture hardly darkens any further, 0 for none.
	float imageCircle;
	float veil;
	float warmth;
	bool hasMark;
	float2 mark;
};

/// One power window: shape 0 off, 1 ellipse, 2 outside it, 3 rectangle, 4 outside it, 5 gradient from the top, 6 from the bottom.
struct LensWindow
{
	uint shape;
	/// All settings of light and colour are neutral.
	bool isPlain;
	bool hasOutline;
	float2 centre;
	float2 size;
	float2 turn;
	float feather;
	float stops;
	float contrast;
	float saturation;
	float3 balance;
};

/// What the sliders of the photo mode have done to the picture before the lens gets it.
struct LensTone
{
	/// All of them are neutral.
	bool isPlain;
	/// Exposure in stops, before the film curve of the game.
	float stops;
	/// Contrast around the middle of the display values.
	float contrast;
	/// Factors that undo the white balance, for long, medium and short waves.
	float3 balance;
};

/// Per-frame values owned by the engine side, not by the lens.
struct LensFrame
{
	/// Full resolution of the HDR target in pixels.
	float2 size;
	/// Focus distance in metres.
	float focusDistance;
	/// Blur radius of an infinitely distant point, as a fraction of the image height.
	float blur;
	/// Lower quality while the camera moves.
	bool isMoving;
	bool isGame;
	/// Things in front of the focus are blurred as little as while playing.
	bool isScene;
	LensTone tone;
};

/// Squeeze from which a disc also gets taller.
static const float LENS_SQUEEZE_GROWS = 2.85;

float LensTaller(float squeeze)
{
	return squeeze > LENS_SQUEEZE_GROWS ? sqrt(squeeze / LENS_SQUEEZE_GROWS) : 1;
}

float3 LensHue(float h)
{
	return saturate(abs(frac(h + float3(0, 2.0 / 3, 1.0 / 3)) * 6 - 3) - 1);
}

/// Coating of a chosen flareColor from 1 to 26, brightest channel at 1.
float3 LensFlareHue(float flareColor)
{
	if (flareColor < 1.5)
		return float3(0.1, 0.3, 1);
	if (flareColor < 2.5)
		return float3(1, 0.46, 0.1);
	return lerp(0.03, 1, LensHue((flareColor - 3) / 24));
}

// <pack>
static const int LENS_PRESETS = 6;
/// clipShape, fringe, fieldCurve, flareThickness of every lens
static const float4 LENS_TABLE_A[6] = { float4(0.0, 0.3, 0.25, 0.2), float4(0.0, 0.3, 0.2, 0.2), float4(0.0, 0.3, 0.15, 0.2), float4(0.0, 0.5, 0.6, 0.2), float4(0.0, 0.4, 0.85, 0.2), float4(0.0, 0.1, 0.0, 0.2) };
/// distortH, distortV, chroma, chromaAxis
static const float4 LENS_TABLE_B[6] = { float4(0.23, 0.19, 0.21, 0.65), float4(0.087, 0.064, 0.18, 0.65), float4(0.03, 0.01, 0.15, 0.65), float4(0.01, 0.01, 0.24, 0.0), float4(-0.0104, -0.0104, 0.14, 0.0), float4(0.0, 0.0, 0.06, 0.0) };
/// edgeSoft, vignette, veil, warmth
static const float4 LENS_TABLE_C[6] = { float4(0.25, 0.38, 0.0, 0.08), float4(0.15, 0.36, 0.0, 0.08), float4(0.1, 0.23, 0.0, 0.08), float4(0.6, 0.5, 0.045, 0.4), float4(0.85, 1.2, 0.0, 0.05), float4(0.1, 0.15, 0.01, 0.0) };
/// bowV, stretchV, flareLens, fullStop
static const float4 LENS_TABLE_D[6] = { float4(1.1, 0.0, 1.0, 2.1), float4(0.0, 0.0, 2.0, 2.1), float4(0.2, 0.0, 3.0, 2.1), float4(1.0, 1.0, 0.0, 1.3), float4(1.0, 1.0, 0.0, 2.3), float4(1.0, 1.0, 0.0, 8.0) };
/// frontRadius, frontAspect, frontMoveX, frontMoveY
static const float4 LENS_TABLE_E[6] = { float4(0.98, 1.1, 0.86, 1.35), float4(1.02, 0.88, 0.8, 0.9), float4(1.08, 0.76, 0.51, 1.2), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0), float4(0.0, 1.0, 0.0, 0.0) };
/// discRim, discRings, discLean, squeezeEdge
static const float4 LENS_TABLE_F[6] = { float4(0.9, 0.0, 0.4, 0.3), float4(0.9, 0.0, 0.4, 0.25), float4(0.9, 0.0, 0.4, 0.2), float4(0.0, 0.16, 0.35, 0.0), float4(0.0, 0.0, 0.0, 0.0), float4(0.0, 0.0, 0.0, 0.0) };
/// Strength of the glow around strong light
static const float LENS_TABLE_GLOW[6] = { 0.5, 0.45, 0.4, 1.0, 0.7, 0.4 };
/// Swirl of every lens itself, in steps of the slider. The slider can go beyond it.
static const uint LENS_OWN_SWIRL[6] = { 20, 20, 20, 20, 24, 5 };
/// How far blur across the circle around the centre departs from blur along it, as a fraction of LENS_MAX_COC in the corner
/// at full aperture for a swirl of 1, softness of what is in focus, and image circle
static const float3 LENS_TABLE_G[6] = { float3(0.0, 0.0, 0.0), float3(0.0, 0.0, 0.0), float3(0.0, 0.0, 0.0), float3(0.0, 0.0, 0.0), float3(0.24, 0.85, 0.7), float3(0.0, 0.0, 0.0) };
/// Nearest focus in metres, how many powers of two a step of the focus is, and the size of the smallest step of the blur
static const float3 LENS_TABLE_H[6] = { float3(0.2, 0.002433647, 0.001), float3(0.2, 0.002433647, 0.001), float3(0.2, 0.002433647, 0.001), float3(0.2, 0.002433647, 0.001), float3(0.2, 0.002433647, 0.001), float3(0.01, 0.003489063, 0.0001) };
/// flareGain, flareLength, flareColor, flareVariant. Lenses without flares get a moderate gain, for when flares are asked for.
static const float4 LENS_FLARE_OWN[6] = { float4(0.55, 0.8, 0.0, 3.0), float4(0.55, 0.8, 0.0, 3.0), float4(0.55, 0.8, 0.0, 3.0), float4(0.4, 0.5, 1.0, 0.0), float4(0.4, 0.5, 1.0, 0.0), float4(0.4, 0.5, 1.0, 0.0) };
/// Coating colour of every look and how much of it covers the colour of the lamp. Row 0 follows the lens.
static const float4 LENS_LOOK_COATING[6] = { float4(1.0, 1.0, 1.0, 0.0), float4(1.0, 1.0, 1.0, 0.0), float4(1.0, 0.46, 0.1, 0.5), float4(1.0, 0.68, 0.3, 0.4), float4(0.1, 0.3, 1.0, 0.85), float4(0.08, 0.62, 1.0, 0.95) };
/// Second colour of every look, for the secondary streaks.
static const float3 LENS_LOOK_ACCENT[6] = { float3(0.35, 0.9, 1.0), float3(0.35, 0.9, 1.0), float3(1.0, 0.6, 0.35), float3(0.6, 1.0, 0.7), float3(1.0, 0.45, 0.8), float3(0.4, 0.6, 1.0) };
/// Colour of the flashlight outside the frame.
static const float3 LENS_LOOK_TORCH[6] = { float3(1.0, 1.0, 1.0), float3(1.0, 1.0, 1.0), float3(1.0, 1.0, 1.0), float3(1.0, 0.78, 0.45), float3(1.0, 1.0, 1.0), float3(1.0, 1.0, 1.0) };
/// How far the ghosts of every look spread, -1 to 1, and the chain they use.
static const float LENS_LOOK_SHIFT[6] = { 0.0, 0.0, 0.0, 0.25, 0.0, -0.25 };
static const uint LENS_LOOK_CHAIN[6] = { 1, 0, 7, 6, 5, 4 };
static const int LENS_CHAIN_MOST = 14;
/// Reflections of the lamp, four rows each: place as a share of the distance of the lamp on the far side of the axis, sideways
/// and upwards, half height in picture heights, width over height for a 1.9x lens; share of the radius over which the edge
/// fades or half thickness of a ring, bright middle 0 to bright rim 1, how open the shape is, light; coating and how much larger
/// red is than green; form (0 disc, 1 ring, 2 moon, 3 star, 4 bar), 1 for straight sides, where the lamp brightens it (-1 near
/// the axis, 1 near the edge), share from which a lamp gets it.
static const float4 LENS_CHAIN_POOL[104] = { float4(-0.72, -0.7, 0.0095, 0.9), float4(1, 0, 0, 0.3), float4(0.75, 0.92, 1, 0.02), float4(0, 0, 0, 0.7), float4(-0.47, -0.47, 0.027, 0.66), float4(0.6, 0.3, 0, 0.17), float4(0.25, 0.9, 1, 0.035), float4(0, 0, 0, 0), float4(-0.37, -0.34, 0.075, 0.7), float4(0.06, 0, 3, 0.13), float4(1, 0.55, 0.3, 0.05), float4(1, 0, 1, 0.4), float4(-0.2, -0.25, 0.095, 0.62), float4(0.95, 0.1, 0, 0.04), float4(0.6, 0.45, 1, 0.02), float4(0, 0, -1, 0.5), float4(0.12, 0.15, 0.006, 4.6), float4(1, 0, 0, 0.24), float4(0.4, 0.92, 1, 0), float4(4, 0, 0, 0.7), float4(0.27, 0.3, 0.036, 0.72), float4(0.5, 0.9, 0, 0.08), float4(0.35, 1, 0.65, 0.035), float4(0, 1, 0, 0.1), float4(0.335, 0.335, 0.01, 0.9), float4(1, 0, 0, 0.4), float4(1, 0.75, 0.35, 0), float4(0, 0, 0, 0.6), float4(0.4, 0.36, 0.0062, 0.95), float4(1, 0, 0, 0.34), float4(1, 0.45, 0.6, 0), float4(0, 0, -1, 0.6), float4(0.5, 0.52, 0.062, 0.8), float4(0.3, 0.6, 0.42, 0.22), float4(1, 0.38, 0.6, 0.05), float4(2, 0, 1, 0.3), float4(0.6, 0.56, 0.078, 0.76), float4(0.24, 0.9, 0, 0.075), float4(0.35, 0.45, 1, 0.035), float4(0, 1, 0, 0.1), float4(0.68, 0.66, 0.112, 0.8), float4(0.07, 0, 2.2, 0.065), float4(0.4, 0.78, 1, 0.04), float4(1, 0, 0, 0.4), float4(0.8, 0.77, 0.05, 0.84), float4(0.22, 0.35, 0.5, 0.42), float4(1, 0.82, 0.6, 0.04), float4(3, 0, 1, 0.3), float4(0.79, 0.84, 0.0145, 0.74), float4(0.9, 0.1, 0, 0.7), float4(0.5, 0.9, 1, 0.02), float4(0, 0, 0, 0.4), float4(0.87, 0.8, 0.0055, 1), float4(1, 0, 0, 0.95), float4(0.85, 0.97, 1, 0), float4(0, 0, -1, 0.6), float4(0.9, 0.87, 0.17, 0.84), float4(0.2, 0.9, 0.22, 0.085), float4(0.25, 0.42, 1, 0.04), float4(2, 0, 1, 0.4), float4(1.04, 1.06, 0.095, 0.7), float4(0.45, 0.5, 0, 0.065), float4(0.2, 0.8, 1, 0.035), float4(0, 1, 0, 0), float4(1.17, 1.14, 0.026, 0.76), float4(0.17, 0, 1.6, 0.19), float4(0.45, 1, 0.8, 0.06), float4(1, 0, 0, 0.4), float4(1.28, 1.23, 0.044, 0.72), float4(0.34, 0.9, 0, 0.15), float4(0.8, 0.45, 1, 0.035), float4(0, 1, 0, 0.3), float4(1.37, 1.3, 0.0085, 5.2), float4(1, 0, 0, 0.22), float4(1, 0.35, 0.8, 0), float4(4, 0, -1, 0.5), float4(1.42, 1.52, 0.085, 0.78), float4(0.18, 0.45, 0.8, 0.17), float4(0.35, 0.95, 0.9, 0.05), float4(3, 0, 1, 0.5), float4(1.52, 1.45, 0.036, 0.8), float4(0.4, 0.5, 0.5, 0.28), float4(1, 0.62, 0.25, 0.05), float4(2, 0, 1, 0.4), float4(1.6, 1.66, 0.011, 0.8), float4(1, 0, 0, 0.3), float4(0.7, 0.9, 1, 0.02), float4(0, 0, 0, 0.7), float4(1.75, 1.7, 0.21, 0.76), float4(0.6, 0.6, 0, 0.036), float4(1, 0.62, 0.25, 0.03), float4(0, 1, 0, 0.4), float4(2.1, 2, 0.12, 0.74), float4(0.8, 0.2, 0, 0.05), float4(1, 0.45, 0.55, 0.05), float4(0, 0, -1, 0.5), float4(0.3, 0.3, 0.46, 1), float4(0.037, 0, 5, 0.028), float4(0.8, 0.9, 1, 0.035), float4(1, 0, 1, 0.45), float4(1, 1, 0.33, 0.8), float4(0.06, 0, 2, 0.026), float4(0.6, 0.75, 1, 0.06), float4(1, 0, -1, 0.45) };
/// Rows of the pool in every chain, the widest first.
static const int LENS_CHAIN_SETS[112] = { 15, 9, 4, 1, 16, 12, 21, 6, -1, -1, -1, -1, -1, -1, 24, 22, 10, 3, 15, 9, 17, 5, 4, 1, 16, 12, 6, 0, 25, 14, 2, 8, 20, 1, 12, 21, 7, 13, -1, -1, -1, -1, 23, 15, 19, 11, 20, 21, 6, 0, 13, -1, -1, -1, -1, -1, 25, 10, 18, 4, 16, 12, 21, 0, 7, -1, -1, -1, -1, -1, 14, 10, 15, 9, 11, 1, 16, 12, 21, 13, -1, -1, -1, -1, 24, 22, 14, 23, 10, 3, 2, 8, 11, 17, 5, 20, 6, 0, 22, 3, 12, 7, 13, -1, -1, -1, -1, -1, -1, -1, -1, -1 };
/// Codes for LensUnpackIris: the irises of the menu and the own ones of the lenses.
static const uint LENS_MENU_IRIS[6] = { 0, 217, 313, 529, 1537, 1561 };
static const uint LENS_OWN_IRIS[6] = { 0, 0, 0, 0, 0, 745 };
/// The same for the apertures.
static const uint LENS_MENU_STOP[13] = { 0, 15, 33, 49, 62, 78, 98, 114, 133, 148, 185, 217, 255 };
static const uint LENS_OWN_STOP[6] = { 49, 49, 49, 0, 58, 185 };
/// flareColor of every colour in the menu.
static const float LENS_MENU_COLOR[10] = { 0.0, 1.0, 2.0, 3.0, 4.0, 6.0, 11.0, 15.0, 21.0, 27.0 };
/// distortH, distortV, chroma, vignette at 200 percent, the same for every lens
static const float4 LENS_STRONG = float4(0.3, 0.42, 0.8, 1.17);
/// bowV, stretchV at 200 percent
static const float2 LENS_STRONG_SHAPE = float2(2.2, 0.0);

/// Blur strength of the smallest step. It stands for no blur at all: the picture stays sharp up to its corners, whatever the lens.
static const float LENS_NO_BLUR = 1e-9;

/// The quality is the third field of the number q; the two before it have this many values together.
static const uint LENS_QUALITY_FROM = 2501;

/// Our values are recognised by vDofParamsFocus1.w, which carries twice the number A. Original values stay below 100.
bool LensIsActive(float4 focus1)
{
	return focus1.w >= 8192;
}

/// a / b with the rounding error of the division removed, from products of 12-bit halves that are exact.
float LensDivide(float a, float b)
{
	precise float result = a / b;
	precise float cr = 4097 * result;
	precise float rHigh = cr - (cr - result);
	precise float rLow = result - rHigh;
	precise float cb = 4097 * b;
	precise float bHigh = cb - (cb - b);
	precise float bLow = b - bHigh;
	precise float rest = (((a - rHigh * bHigh) - rHigh * bLow) - rLow * bHigh) - rLow * bLow;
	precise float corrected = result + rest / b;
	return corrected;
}

/// The codes A, P3, q and r that lens_pack.lua sends through the focus constants. While playing all four are whole numbers. In a
/// photo A and r are floats whose exponents carry one value more; they come back with the exponent above the mantissa, A
/// with the highest bit set.
uint4 LensReadCodes(float4 focus0, float4 focus1)
{
	precise float r = focus0.w * focus1.w;
	uint4 code = (uint4)round(float4(min(focus1.w, 33554432.0) * 0.5, 1 / focus0.x, LensDivide(-focus0.y, focus0.x) * 2048, min(r, 2097152.0)));
	[branch] if (focus1.w >= 33554432.0)
	{
		uint bits = asuint(focus1.w);
		code.x = 2147483648u | ((bits >> 23) - 152u) << 23 | (bits & 8388607u);
		uint lift = (asuint(r * 1.000000954) >> 23) - 148u;
		code.w = lift << 21 | ((uint)round(r * asfloat((127u - lift) << 23)) - 2097152u);
	}
	return code;
}

uint LensTakeIndex(inout uint code, uint levels)
{
	uint index = code % levels;
	code /= levels;
	return index;
}

float LensTake(inout uint code, uint levels, float lo, float hi)
{
	return lo + LensTakeIndex(code, levels) * (hi - lo) / (levels - 1);
}

/// Slider position 0..2: 0 is no effect, 1 the lens itself, 2 the strong setting shared by all lenses.
float LensSlide(float slider, float own, float strong)
{
	return slider <= 1 ? own * slider : lerp(own, strong, slider - 1);
}

/// Factors for LensStretch from distortH, distortV and bowV, stretchV.
float4 LensBend(float2 distort, float2 shape)
{
	return float4(distort.x, distort.x * shape.x, distort.y, distort.y * shape.y);
}

float4 LensDistortion(uint lens, float slider)
{
	float4 own = LensBend(LENS_TABLE_B[lens].xy, LENS_TABLE_D[lens].xy);
	return slider <= 1 ? own * slider : lerp(own, LensBend(LENS_STRONG.xy, LENS_STRONG_SHAPE), slider - 1);
}

/// Positions of the autofocus points in the finished picture, on the rule of thirds grid of the photo mode.
float2 LensFocusPoint(uint index)
{
	static const float2 points[9] = { float2(0.5, 0.5), float2(0.5, 1 / 3.0), float2(0.5, 2 / 3.0), float2(1 / 3.0, 0.5), float2(2 / 3.0, 0.5),
		float2(1 / 3.0, 1 / 3.0), float2(2 / 3.0, 1 / 3.0), float2(1 / 3.0, 2 / 3.0), float2(2 / 3.0, 2 / 3.0) };
	return points[min(index, 8u)];
}

struct LensPhoto
{
	LensParams lens;
	/// Squared focal length over T-stop times sensor height, in metres.
	float blurStrength;
	LensFocus focus;
	/// Lower quality while the camera moves.
	bool isMoving;
	/// Played instead of photographed: hands, weapons and the horse stay sharp.
	bool isGame;
	/// Photo of a paused scene, where things in front of the focus are blurred as little as while it runs.
	bool isScene;
	LensScreen glass;
	LensTone tone;
};

/// UberPostParams2.y is the only constant of the full-screen pass that is not smoothed over time. The original value, a
/// grain scale, stays far below 1024.
bool LensScreenIsActive(float code)
{
	return code >= 1024;
}

/// 4096 leaves the image unchanged.
LensScreen LensUnpackScreen(float value)
{
	uint rest = (uint)round(value) - 4096;
	uint preset = LensTakeIndex(rest, 7);
	float distortion = LensTake(rest, 45, 0, 2);
	float chroma = LensTake(rest, 45, 0, 2);
	float vignette = LensTake(rest, 41, 0, 2);
	uint mark = LensTakeIndex(rest, 10);
	LensScreen S = (LensScreen)0;
	S.isMoving = rest > 0;
	S.isGame = preset == 0 && S.isMoving;
	if (preset > 0 || S.isGame)
	{
		uint lens = min(S.isGame ? (uint)round(distortion * 22) : preset - 1, 5u);
		if (S.isGame)
			distortion = 0;
		S.isActive = true;
		S.distortion = LensDistortion(lens, distortion);
		S.chroma = LensSlide(chroma, LENS_TABLE_B[lens].z, LENS_STRONG.z);
		S.chromaAxis = LENS_TABLE_B[lens].w;
		S.edgeSoft = LENS_TABLE_C[lens].x;
		S.vignette = LensSlide(vignette, LENS_TABLE_C[lens].y, max(LENS_STRONG.w, 1.2 * LENS_TABLE_C[lens].y));
		S.imageCircle = LENS_TABLE_G[lens].z;
		S.veil = LENS_TABLE_C[lens].z;
		S.warmth = LENS_TABLE_C[lens].w;
		S.hasMark = mark > 0;
		S.mark = LensFocusPoint(max(mark, 1) - 1);
	}
	return S;
}

/// The sliders of the photo mode for the picture, from the fields exposure, contrast and balance of the third number and the signs of the third and the second one.
LensTone LensToneOf(uint code, uint fine, uint half_)
{
	LensTone T;
	T.isPlain = code == 12442u && fine == 1u && half_ == 0;
	T.stops = LensTakeIndex(code, 73) / 8.0 - 4;
	T.contrast = exp2((2 * (int)LensTakeIndex(code, 20) + (int)fine - 21) / 12.0);
	float cold = 1.538461538 * (1 - (2 * code + half_) / 16.0);
	float x = 0.31271 - cold * (cold < 0 ? 0.1 : 0.05);
	float y = 2.87 * x - 3 * x * x - 0.275;
	float3 white = float3(x / y, 1, (1 - x - y) / y);
	T.balance = float3(dot(white, float3(0.7328, 0.4296, -0.1624)), dot(white, float3(-0.7036, 1.6975, 0.0061)), dot(white, float3(0.003, 0.0136, 0.9834))) / float3(0.949237, 1.03542, 1.08728);
	return T;
}

/// Reads one of the three float numbers. Whole numbers in floats with a last digit of at least 128: x is the mantissa, y the
/// exponent. The ordinary values of the engine are far smaller; then isSent is false.
uint2 LensReadFlareCode(float value, out bool isSent)
{
	uint bits = asuint(value) & 2147483647u;
	isSent = bits >= 1317011456u && bits < 2122317824u;
	return uint2(bits & 8388607u, (bits >> 23) - 157u);
}

/// The third number, cut into parts that a 16 bit channel holds exactly. The engine gives it only to the first pass.
float4 LensPackThird(float value)
{
	uint bits = asuint(value);
	return float4(bits & 2047, bits >> 11 & 2047, bits >> 22, 1);
}

float LensUnpackThird(float4 texel)
{
	uint3 parts = (uint3)round(texel.xyz);
	return texel.a > 0.5 ? asfloat(parts.x | parts.y << 11 | parts.z << 22) : 0;
}

/// Colours of the flashlight that can be chosen instead of the one of the look.
static const float3 LENS_PLACE_TINTS[8] = { float3(1.0, 1.0, 1.0), float3(1.0, 0.78, 0.45), float3(1.0, 0.5, 0.16), float3(0.25, 0.5, 1.0), float3(0.2, 0.85, 1.0), float3(0.35, 1.0, 0.45), float3(0.7, 0.35, 1.0), float3(1.0, 0.18, 0.1) };

/// What the codes hold in the same way for photos and for playing, and everything the lens itself adds.
void LensUnpackLens(inout LensPhoto O, uint4 code, uint lens, uint focus, uint stop)
{
	uint rest = code.z;
	O.lens.taller = LensTaller(O.lens.squeeze);
	uint swirl = LensTakeIndex(rest, 61);
	uint ownSwirl = LENS_OWN_SWIRL[lens];
	O.lens.swirl = min(swirl, ownSwirl) * 2.0 / 40;
	O.lens.twist = (max(swirl, ownSwirl) - ownSwirl) / (60.0 - ownSwirl);
	O.lens.edge = LensTake(rest, 41, -1.0, 1.0);
	uint quality = LensTakeIndex(rest, 5);
	O.isMoving = quality > 0 && quality != 3;
	O.isGame = quality == 2;
	O.isScene = quality > 2;
	O.blurStrength = LENS_TABLE_H[lens].z * exp2(rest * 0.054250143);
	float4 table = LENS_TABLE_A[lens];
	O.lens.clipShape = table.x;
	O.lens.fringe = table.y;
	O.lens.fieldCurve = table.z;
	O.lens.flareThickness = table.w;
	O.lens.frontStop = LENS_TABLE_E[lens];
	O.lens.flareLens = (uint)LENS_TABLE_D[lens].z;
	O.lens.disc = LENS_TABLE_F[lens];
	O.lens.astigmatism = LENS_TABLE_G[lens].x;
	O.lens.softness = LENS_TABLE_G[lens].y;
	O.lens.imageCircle = LENS_TABLE_G[lens].z;
	[flatten] if (rest == 0)
	{
		O.blurStrength = LENS_NO_BLUR;
		O.lens.fieldCurve = 0;
		O.lens.softness = 0;
	}
	O.lens.flareGain = LensSlide(O.lens.flare.strength, LENS_FLARE_OWN[lens].x, 1.0);
	O.lens.flareLength = LensSlide(O.lens.flare.length_, LENS_FLARE_OWN[lens].y, 1.0);
	O.lens.opening = min(LENS_TABLE_D[lens].w / (1.3 * exp2(stop * 0.014201915)), 1);
	O.focus = (LensFocus)0;
	O.focus.nearest = min(LENS_TABLE_H[lens].x, 0.02);
	if (focus < 729)
	{
		float trim = (focus % 81) * 0.025 - 1;
		O.focus.point_ = LensFocusPoint(focus / 81);
		O.focus.scale = 1 + 0.2 * trim * (0.35 + 0.65 * abs(trim));
	}
	else
		O.focus.metres = focus >= 4825 ? 100000 : LENS_TABLE_H[lens].x * exp2((focus - 729.0) * LENS_TABLE_H[lens].y);
}

void LensUnpackIris(inout LensParams L, uint iris)
{
	L.blades = 14;
	L.curvature = 1;
	if (iris >= 1537)
	{
		L.shape = 1 + (iris - 1537) / 12;
		L.rotation = ((iris - 1537) % 12) / 12.0;
	}
	else if (iris > 0)
	{
		L.blades = 3 + (iris - 1) / 96;
		L.curvature = ((iris - 1) / 12 % 8) / 8.0;
		L.rotation = ((iris - 1) % 12) / 12.0;
	}
}

/// The lens while playing. code is the result of LensReadCodes.
LensPhoto LensUnpackPlayed(uint4 code)
{
	LensPhoto O = (LensPhoto)0;
	uint rest = code.x - 4096;
	LensUnpackIris(O.lens, LensTakeIndex(rest, 1573));
	O.lens.squeeze = 1 + LensTakeIndex(rest, 61) * 2.0 / 40;
	uint lens = min(LensTakeIndex(rest, 6), 5u);
	rest = code.y - 1;
	O.lens.flare.strength = LensTake(rest, 21, 0, 2);
	O.lens.flare.length_ = LensTake(rest, 21, 0, 2);
	O.lens.distortion = LensDistortion(lens, LensTake(rest, 45, 0, 2));
	O.lens.highlight = LensTake(rest, 17, 0.0, 1.0);
	O.lens.flareColor = LENS_FLARE_OWN[lens].z;
	O.lens.flareVariant = LENS_FLARE_OWN[lens].w;
	O.lens.glow = LENS_TABLE_GLOW[lens];
	O.tone.isPlain = true;
	LensUnpackLens(O, code, lens, code.w % 4826, code.w / 4826 - 1);
	O.lens.flare.coating = O.lens.flareColor < 0.5 ? float4(1, 1, 1, 0) : float4(LensFlareHue(O.lens.flareColor), 0.6);
	return O;
}

/// Everything about a photo. code is the result of LensReadCodes, carried what vDofParamsFocus1.xyz bring: x the glass, y and z
/// more about the flares. Aberration, vignette and distortion need nothing but x, which may also hold the code of the
/// full-screen pass. A number that does not arrive leaves the flares as the lens and the look have them.
LensPhoto LensUnpackPhoto(uint4 code, float3 carried)
{
	LensPhoto O = (LensPhoto)0;
	LensParams L = (LensParams)0;
	LensFlareSettings S = (LensFlareSettings)0;
	uint rest = code.x & 8388607u;
	uint iris = LensTakeIndex(rest, 8);
	L.squeeze = 1 + LensTakeIndex(rest, 61) * 2.0 / 40;
	uint lens = min(LensTakeIndex(rest, 6), 5u);
	LensUnpackIris(L, iris > 0 ? LENS_MENU_IRIS[min(iris - 1, 5u)] : LENS_OWN_IRIS[lens]);
	S.streak = LensTake(rest, 21, 0.0, 2.0);
	S.halation = LensTake(rest, 21, 0.0, 2.0);
	S.look = min(LensTakeIndex(rest, 6), 5u);
	rest = code.x >> 23 & 63u;
	S.torchPlace.x = LensTake(rest, 61, -1.5, 1.5);
	rest = code.y - 1;
	L.highlight = LensTake(rest, 17, 0.0, 1.0);
	float distortion = LensTake(rest, 45, 0, 2);
	S.strength = LensTake(rest, 21, 0, 2);
	S.shift.x = LensTake(rest, 41, -1.0, 1.0);
	rest = code.w & 2097151u;
	uint focus = LensTakeIndex(rest, 4826);
	rest -= 1;
	uint stop = LensTakeIndex(rest, 14);
	stop = stop > 0 ? LENS_MENU_STOP[min(stop - 1, 12u)] : LENS_OWN_STOP[lens];
	S.softness = LensTake(rest, 21, 0.0, 1.0);
	rest = code.w >> 21;
	S.torchPlace.y = LensTake(rest, 61, -1.5, 1.5);

	bool hasFirst, hasSecond, hasThird;
	uint2 first = LensReadFlareCode(carried.x, hasFirst);
	uint2 second = LensReadFlareCode(carried.y, hasSecond);
	uint2 third = LensReadFlareCode(carried.z, hasThird);
	S.ghosts = 1;
	S.sensitivity = 0.5;
	S.variation = 1;
	S.ghostSharp = 0.5;
	if (hasFirst)
	{
		rest = first.x;
		O.glass.isActive = true;
		O.glass.distortion = LensDistortion(lens, distortion);
		O.glass.chroma = LensSlide(LensTake(rest, 45, 0, 2), LENS_TABLE_B[lens].z, LENS_STRONG.z);
		O.glass.chromaAxis = LENS_TABLE_B[lens].w;
		O.glass.edgeSoft = LENS_TABLE_C[lens].x;
		O.glass.vignette = LensSlide(LensTake(rest, 41, 0, 2), LENS_TABLE_C[lens].y, max(LENS_STRONG.w, 1.2 * LENS_TABLE_C[lens].y));
		O.glass.imageCircle = LENS_TABLE_G[lens].z;
		O.glass.veil = LENS_TABLE_C[lens].z;
		O.glass.warmth = LENS_TABLE_C[lens].w;
		O.glass.hasMark = LensTakeIndex(rest, 2) > 0;
		S.ghosts = LensTake(rest, 21, 0.0, 2.0);
		S.sensitivity = LensTake(rest, 11, 0.0, 1.0);
		S.ghostSet = LensTakeIndex(rest, 9);
		rest = first.y;
		S.variation = LensTake(rest, 9, 0.0, 2.0);
		S.ghostSharp = LensTake(rest, 9, 0.0, 1.0);
	}
	else if (LensScreenIsActive(carried.x) && carried.x < 16777216.0)
		O.glass = LensUnpackScreen(carried.x);
	L.distortion = O.glass.distortion;

	S.length_ = 1;
	S.side = 1;
	S.glow = 1;
	S.ghostSize = 1;
	L.flareColor = LENS_FLARE_OWN[lens].z;
	L.flareVariant = LENS_FLARE_OWN[lens].w;
	if (hasSecond)
	{
		rest = second.x;
		S.length_ = LensTake(rest, 21, 0, 2);
		S.side = LensTake(rest, 21, 0.0, 2.0);
		S.glow = LensTake(rest, 21, 0.0, 2.0);
		S.torch = LensTake(rest, 21, 0.0, 2.0);
		S.shift.y = LensTake(rest, 41, -1.0, 1.0);
		rest = second.y;
		L.flareColor = LENS_MENU_COLOR[min(LensTakeIndex(rest, 10), 9u)];
		S.ghostSize = LensTake(rest, 9, 0.0, 2.0);
	}
	S.coating = LENS_LOOK_COATING[S.look];
	if (L.flareColor < 26.5)
		S.coating = L.flareColor < 0.5 ? float4(1, 1, 1, 0) : float4(LensFlareHue(L.flareColor), max(S.coating.a, 0.6));
	S.accent = LENS_LOOK_ACCENT[S.look];
	S.torchColor = LENS_LOOK_TORCH[S.look];
	S.ghostShift = LENS_LOOK_SHIFT[S.look];
	S.ghostSet = S.ghostSet > 0 ? S.ghostSet - 1 : LENS_LOOK_CHAIN[S.look];

	S.streakAxis = float2(1, 0);
	S.torchCoating = 1;
	S.streakSize = 1;
	uint tone = 12442u, fine = 1;
	if (hasThird)
	{
		rest = third.x;
		int turn = (int)LensTakeIndex(rest, 37) - 18;
		if (turn != 0)
			sincos(radians(5.0 * turn), S.streakAxis.y, S.streakAxis.x);
		uint tint = min(LensTakeIndex(rest, 9), 8u);
		if (tint > 0)
		{
			S.torchColor = LENS_PLACE_TINTS[tint - 1];
			S.torchCoating = 0.3;
		}
		tone = rest;
		fine = 1 - (asuint(carried.z) >> 31);
		rest = third.y;
		S.streakSize = LensTake(rest, 9, 0.0, 2.0);
		S.ghostBlur = LensTake(rest, 9, 0.0, 1.0);
	}
	O.tone = LensToneOf(tone, fine, hasSecond ? asuint(carried.y) >> 31 : 0);
	S.exposed = exp2(O.tone.stops * (O.tone.stops < 0 ? 1 : 0.5));
	S.streakSize = pow(2.5, S.streakSize - 1);
	S.ghostSize = exp2(S.ghostSize - 1);
	L.glow = LensSlide(S.halation, LENS_TABLE_GLOW[lens], 3.5);
	L.flare = S;
	O.lens = L;
	LensUnpackLens(O, code, lens, focus, stop);
	O.glass.isMoving = O.isMoving;
	O.glass.mark = O.focus.point_;
	return O;
}

/// Power windows, applied one after another.
static const int LENS_WINDOWS = 4;

/// Whole number below 2^24 in a parameter that must not show in the shader of the game: a value below 3e-10. The two lowest bits
/// absorb the rounding of parameters that the game multiplies on the way. 0 for every other value.
float LensTinyCode(float value)
{
	uint code = ((asuint(value) + 2) >> 2) - 182452224u;
	return code < 16777216u ? code : 0;
}

/// Whole number below 2^23 in the interlacing that starts the full-screen pass, which is then between 0.0078 and 0.0156. 0
/// for every other value.
float LensSwitchCode(float value)
{
	uint code = asuint(value) - 1006632960u;
	return code < 8388608u ? code : 0;
}

/// Whole number in UberPostParams2.y when that is below -4096. 0 for the codes of a lens.
float LensTileCode(float value)
{
	return max(-value - 4096, 0);
}

/// A first code of a power window below this is a value of the game itself and means no window.
static const float LENS_WINDOW_TAG = 4096;

/// The three codes of one power window.
LensWindow LensUnpackWindow(float3 codes)
{
	LensWindow W = (LensWindow)0;
	if (codes.x < LENS_WINDOW_TAG)
		return W;
	uint code = (uint)round(codes.x) - 4096;
	W.centre.x = LensTake(code, 201, 0, 1);
	W.centre.y = LensTake(code, 201, 1, 0);
	uint stops = LensTakeIndex(code, 61);
	W.stops = stops * 0.1 - 3;
	W.shape = code + 1;
	code = (uint)round(codes.y);
	W.size.x = 0.03 * pow(50, LensTake(code, 61, 0, 1));
	W.size.y = 0.03 * pow(50, LensTake(code, 61, 0, 1));
	float angle = radians(LensTake(code, 101, -90, 90));
	W.turn = float2(cos(angle), sin(angle));
	W.feather = LensTake(code, 41, 0, 1);
	code = (uint)round(codes.z);
	W.isPlain = stops == 30 && code % 2825761 == 1412880;
	W.contrast = LensTake(code, 41, -0.5, 0.5);
	W.saturation = LensTake(code, 41, -1, 1);
	W.balance = LensTake(code, 41, -1, 1) * float3(0.55, 0, -0.75);
	W.balance += LensTake(code, 41, -1, 1) * float3(0.2, -0.3, 0.2);
	W.hasOutline = code > 0;
	return W;
}

/// Colour look: which one, 0 for none, its strength from 0 to 1 and the split tone from -1 to 1.
struct LensLook
{
	bool isOn;
	uint profile;
	float strength;
	float split;
};

/// Contrast, its pivot, black and the way from black to white of every look, on the brightness of OKLab.
static const float4 LENS_LOOK_TONE[10] = { float4(0.45, 0.46, 0, 1), float4(0.65, 0.45, 0.02, 0.965), float4(0.15, 0.42, 0.04, 0.96), float4(0.3, 0.4, 0, 1), float4(0.35, 0.54, 0.03, 0.9), float4(0.95, 0.44, 0, 1), float4(0, 0.5, 0.14, 0.78), float4(0.5, 0.46, 0, 0.97), float4(0.2, 0.5, 0, 0.66), float4(0.45, 0.46, 0, 1) };
/// Matrix of the colours a and b.
static const float4 LENS_LOOK_COLOUR[10] = { float4(0.770094, 0.222524, 0.222524, 0.949906), float4(1.01198, 0.0738606, 0.0738606, 1.03802), float4(0.792897, 0.0994845, 0.0994845, 0.927103), float4(0.511165, -0.0324076, 0.0773473, 0.533083), float4(0.558664, 0.104936, 0.104936, 0.551336), float4(0.338316, 0.0135906, 0.0652104, 0.399882), float4(0.721486, -0.0554322, 0.0718152, 0.732958), float4(0.783953, 0.147721, 0.147721, 0.836047), float4(0.224019, 0.015, 0.015, 0.275981), float4(0, 0, 0, 0) };
/// Tint of dark and of bright parts.
static const float4 LENS_LOOK_TINT[10] = { float4(-0.0345283, -0.0333436, 0.00732126, 0.0164438), float4(0.00207055, 0.00772741, 0.0111101, 0.0363396), float4(0.0209325, 0.0267924, 0.0201852, 0.0586222), float4(-0.0126785, -0.0271892, -0.0135446, -0.0173362), float4(-0.0280955, -0.0131012, -0.0137873, -0.00243107), float4(-0.00321394, -0.00383022, 3.67394e-19, 0.006), float4(0.00362347, -0.013523, -0.00209174, 0.0239087), float4(-0.00590404, -0.0334835, 0.0215957, 0.0406156), float4(-0.007069, -0.033257, -0.0123127, -0.0338289), float4(-0, -0, 0, 0) };
/// Colour filter in front of the lens: colours along xy get brighter. z is added to the share of the colour in the brightest parts.
/// w is the share of a cold tint that skin does not take.
static const float4 LENS_LOOK_FILTER[10] = { float4(0, 0, -0.15, 0.65), float4(0, 0, -0.25, 0.65), float4(0, 0, -0.05, 0.65), float4(0, 0, -0.3, 0.65), float4(0, 0, -0.2, 0.8), float4(0, 0, -0.5, 0.65), float4(0, 0, -0.2, 0.65), float4(0, 0, 0.05, 0.8), float4(0.0569402, 0.212504, -0.2, 0), float4(0.15, 0.259808, -1, 0.65) };
/// Tint of dark and of bright parts at the left and at the right end of the split tone slider.
static const float4 LENS_LOOK_SPLIT[2] = { float4(0.0335516, 0.0497423, -0.0335516, -0.0497423), float4(-0.0359961, -0.0428985, 0.0293893, 0.0404508) };
/// The same share for the split tone alone.
static const float LENS_LOOK_GUARD = 0.65;
/// Direction of the colour of skin.
static const float2 LENS_LOOK_SKIN = float2(0.615661, 0.788011);

/// The look in the colour tint of the full-screen pass, which sits a few steps of 2^-20 above 1 then. Every other tint is one of the game.
LensLook LensUnpackLook(float3 tint)
{
	LensLook O = (LensLook)0;
	float3 sent = (tint - 1) * 1048576.0;
	float3 code = round(sent);
	O.isOn = all(abs(sent - code) < 0.25) && all(code >= float3(64, 0, 0)) && all(code <= float3(74, 100, 200));
	O.profile = O.isOn ? (uint)code.x - 64 : 0;
	O.strength = code.y / 100.0;
	O.split = (code.z - 100.0) / 100.0;
	return O;
}
// </pack>

float LensLuma(float3 c)
{
	return dot(c, float3(0.2126, 0.7152, 0.0722));
}

float LensMax(float3 c)
{
	return max(c.r, max(c.g, c.b));
}

/// The game runs depth of field on the finished image: gamma encoded, 0 to 1, after exposure and tone mapping. Lenses mix
/// light, so everything here works on an estimate of the light behind the image. The brightest channel decides, so the
/// hue stays; a clipped channel becomes 10.
float3 LensFromDisplay(float3 c)
{
	c = pow(saturate(c), 2.2);
	return c / (1.1 - LensMax(c));
}

/// Inverse of LensFromDisplay. Light above 10 burns out to white.
float3 LensToDisplay(float3 c)
{
	c = max(c, 0);
	float top = LensMax(c);
	float3 scaled = c * (1.1 / (1 + top));
	float burn = saturate((top - 10) / (top + 30));
	return pow(saturate(lerp(scaled, 1, burn)), 1 / 2.2);
}

/// Film curve of the game (CommonColorTransforms.cfi) before it is scaled to its white point.
float3 LensFilm(float3 c)
{
	return (c * (0.22 * c + 0.03) + 0.002) / (c * (0.22 * c + 0.3) + 0.06) - 1 / 30.0;
}

/// White point of the film curve of the game.
static const float LENS_FILM_WHITE = 6;

/// Display values to the light before the film curve of the game, 0 to LENS_FILM_WHITE.
float3 LensUndoFilm(float3 display)
{
	float3 c = saturate(display);
	c = lerp(c / 12.92, pow((c + 0.055) / 1.055, 2.4), step(0.04045, c));
	float3 y = c * LensFilm(LENS_FILM_WHITE).x + 1 / 30.0;
	float3 a = 0.22 * (1 - y);
	float3 b = 0.3 * y - 0.03;
	return max((b + sqrt(max(b * b + 4 * a * (0.06 * y - 0.002), 0))) / (2 * a), 0);
}

/// Values after the film curve, 0 to 1, as display values.
float3 LensEncode(float3 c)
{
	return lerp(c * 12.92, 1.055 * pow(max(c, 1e-6), 1 / 2.4) - 0.055, step(0.0031308, c));
}

/// Display values as the film curve of the game has left them, before its white balance and contrast.
float3 LensGradeBack(float3 display, LensTone T)
{
	float3 c = (display - 0.5) / T.contrast + 0.5;
	float3 waves = float3(dot(c, float3(0.390405, 0.549941, 0.00892632)), dot(c, float3(0.0708416, 0.963172, 0.00135775)), dot(c, float3(0.0231082, 0.128021, 0.936245))) * T.balance;
	return float3(dot(waves, float3(2.85847, -1.62879, -0.024891)), dot(waves, float3(-0.210182, 1.1582, 0.000324281)), dot(waves, float3(-0.041812, -0.118169, 1.06867)));
}

/// Light before the film curve that a display value would come from without contrast, white balance and exposure of the photo mode.
/// The game applies the exposure to the light, the other two to the finished display values.
float3 LensToneBack(float3 display, LensTone T)
{
	return LensUndoFilm(LensGradeBack(display, T)) * exp2(-T.stops);
}

/// How the game would show a pixel with the picture sliders of the photo mode at neutral. Lamps are told apart by this value, so the
/// sliders cannot add or remove one. A low contrast hides a burnt out channel, which only the value before it shows. Red cut off at black
/// stays black, or dark things would look warm. A brightened picture has burnt out channels whose light is lost. guess = 1 takes
/// it from blue, which burns out last around a flame, and calls a white pixel a lamp; 0 takes the least it can have been and
/// no colour, as for a wall in the sun. A cold white balance burns out the blue of every pale wall; only green still tells it from a lamp, and red and green tell how blue it was. A warm one takes red in the same way. isNight trusts what is left of a picture under the strongest white balance.
float3 LensPlain(float3 display, LensTone T, float guess, bool isNight = false)
{
	[branch] if (T.isPlain)
		return display;
	float3 graded = LensGradeBack(saturate(display), T);
	graded.r *= smoothstep(0, 0.02, display.r);
	float3 light = LensUndoFilm(graded) * exp2(-T.stops);
	float3 most = LensToneBack(1, T);
	float tilt = saturate(4 * LensMax(abs(T.balance - 1)));
	float3 burnt = smoothstep(0.965, 0.98, max(display, graded)) * saturate(LENS_FILM_WHITE - light);
	float isWhite = burnt.b * max(smoothstep(0.2, 0.7, most.b), tilt * burnt.g * (isNight ? smoothstep(0.9, 1.4, most.g) : smoothstep(1.6, 2.2, most.g)));
	isWhite *= smoothstep(0.86, 0.97, light.g / most.g);
	float isTurned = saturate(24 * LensMax(abs(T.balance - 1)));
	light.g = lerp(light.g, max(light.g, light.r), burnt.g * isTurned);
	float share = saturate(light.g / max(light.r, 1e-4));
	light.b = lerp(light.b, max(light.b, light.g * share * share), burnt.b * isTurned);
	float3 flame = lerp(min(float3(14.5, 3.3, 0) * pow(max(light.b, 1e-4), 0.6), LENS_FILM_WHITE), LENS_FILM_WHITE, isWhite);
	flame.r = lerp(flame.r, min(flame.r, light.g * sqrt(light.g / max(light.b, 1e-4))), burnt.r * (1 - burnt.g) * isTurned);
	light = lerp(light, max(light, lerp(LensMax(light), flame, guess)), max(burnt, isWhite * tilt * guess));
	light = lerp(light, light.g, LensMax(burnt) * tilt * (1 - guess));
	return LensEncode(saturate(LensFilm(light) / LensFilm(LENS_FILM_WHITE).x));
}

/// LensPlain for eight places read together. With the sliders at neutral they stay as they are, and what follows need not wait for one after the other.
void LensPlainRow(inout float3 display[8], LensTone T, float guess, bool isNight = false)
{
	[branch] if (!T.isPlain)
		[loop] for (int i = 0; i < 8; i++)
			display[i] = LensPlain(display[i], T, guess, isNight);
}

/// Most taps of one gather kernel.
int LensTapLimit(LensParams L, LensFrame F)
{
	if (F.isMoving)
		return 98;
	if (L.astigmatism > 0 && L.shape < 0.5)
		return 800;
	return L.edge > 0.6 || (L.shape > 0.5 && L.shape < 2.5) ? 1500 : L.edge > 0.3 ? 1100 : 640;
}

/// Taps for a kernel of the given radius in layer texels: nearly two per texel until the limit is reached. The evenly lit discs of the Arcanas, cut by a front
/// aperture, need fewer from a few texels on; a bright rim as that of the Helios would show it.
int LensTaps(float radius, int limit, bool hasFront)
{
	float perTexel = hasFront ? lerp(1.8, 1.1, smoothstep(3, 7, radius)) : 1.8;
	return clamp((int)(LENS_PI * radius * radius * perTexel), 16, limit);
}

/// Half of the frame height in field units: the corner of a 16:9 frame has length 1, whatever the real frame is.
static const float LENS_HALF_HEIGHT = 0.49026;
/// Horizontal field at the side of a 16:9 frame, squared.
static const float LENS_SIDE = 0.75965;
/// How much the character of the lens may still grow beyond the sides of 16:9.
static const float LENS_BEYOND = 0.2;

float2 LensHalfFrame(LensFrame F)
{
	return float2(F.size.x / F.size.y, 1) * LENS_HALF_HEIGHT;
}

/// Position relative to the optical axis, in units tied to the frame height: a wider frame sees more of the same image.
float2 LensField(float2 uv, LensFrame F)
{
	return (uv * 2 - 1) * LensHalfFrame(F);
}

/// Horizontal field at the side of a 2.4:1 frame, squared. Straight lines keep bending up to here.
static const float LENS_BEND_SIDE = 1.3845;

/// Squared position whose horizontal part levels off beyond side.
float2 LensSquaresWithin(float2 f, float side)
{
	float x = f.x * f.x;
	if (x > side)
		x = side + LENS_BEYOND * (1 - exp((side - x) / LENS_BEYOND));
	return float2(x, f.y * f.y);
}

/// Squared position. Beyond the sides of 16:9 the horizontal part levels off, so an ultrawide frame continues the picture
/// instead of darkening and softening it further.
float2 LensSquares(float2 f)
{
	return LensSquaresWithin(f, LENS_SIDE);
}

/// Squared distance from the axis for everything that grows towards the edge.
float LensSpread(float2 f)
{
	float2 s = LensSquares(f);
	return s.x + s.y;
}

float2 LensFieldToUv(float2 field, LensFrame F)
{
	return field / LensHalfFrame(F) * 0.5 + 0.5;
}

/// Engine constants to frame values. blurStrength is B from lens_pack.lua: focal length squared over T-stop times sensor
/// height, in metres. Divided by the focus distance it is the blur diameter of an infinitely distant point.
LensFrame LensMakeFrame(float2 size, float focusDistance, float blurStrength, bool isMoving, bool isGame)
{
	LensFrame F = (LensFrame)0;
	F.size = size;
	F.focusDistance = max(focusDistance, 0.005);
	F.blur = 0.5 * blurStrength / F.focusDistance;
	F.isMoving = isMoving;
	F.isGame = isGame;
	return F;
}

/// Distortion factors of a position: k holds the horizontal stretch per x squared and y squared, then the vertical one.
float2 LensStretch(float2 f, float4 k)
{
	float2 s = LensSquaresWithin(f, LENS_BEND_SIDE);
	return 1 + float2(dot(k.xy, s), dot(k.zw, s));
}

/// Scale that keeps every output pixel inside the rendered frame; Lens.fovScale in lens_pack.lua is its inverse.
float LensAutoScale(float4 k, LensFrame F)
{
	float2 corner = LensStretch(LensHalfFrame(F), max(k, 0));
	return 1 / max(corner.x, corner.y);
}

/// Maps an output position to the position in the undistorted render. Positive coefficients are barrel distortion.
float2 LensWarp(float2 uv, float4 k, LensFrame F)
{
	float2 f = LensField(uv, F);
	return LensFieldToUv(f * LensStretch(f, k) * LensAutoScale(k, F), F);
}

/// Inverse of LensWarp.
float2 LensUnwarp(float2 uv, float4 k, LensFrame F)
{
	float2 target = LensField(uv, F) / LensAutoScale(k, F);
	float2 f = target / LensStretch(target * 0.8, k);
	[unroll] for (int i = 0; i < 8; i++)
		f = lerp(f, target / LensStretch(f, k), 0.75);
	return LensFieldToUv(f, F);
}

/// Blur radius the curved field adds in the corner of a 16:9 frame at full aperture for fieldCurve 1, as a fraction of the
/// image height. The same at every focus distance.
static const float LENS_CURVE_BLUR = 0.0065;

float LensCurveBlur(float2 uv, LensParams L, LensFrame F)
{
	return LENS_CURVE_BLUR * L.fieldCurve * L.opening * LensSpread(LensField(uv, F));
}

/// Focus distance in metres. Autofocus takes the nearest surface that fills a part of a small window around its point,
/// so a head against the sky is caught and a single stray pixel is not.
float LensFocusDistance(Texture2D<float4> depthTex, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 size, LensPhoto P)
{
	if (P.focus.metres > 0)
		return P.focus.metres;
	LensFrame F = (LensFrame)0;
	F.size = size;
	float2 at = LensWarp(P.focus.point_, P.lens.distortion, F) + depthOffset;
	float depth[25];
	int i;
	[unroll] for (i = 0; i < 25; i++)
		depth[i] = depthTex.SampleLevel(pointClamp, at + (float2(i % 5, i / 5) - 2) * 0.0075 * float2(size.y / size.x, 1), 0).x * depthScale;
	float nearest = 1e9;
	[unroll] for (i = 0; i < 25; i++)
	{
		float together = 0, sum = 0;
		float slack = min(0.02, 0.06 * depth[i]);
		[unroll] for (int k = 0; k < 25; k++)
		{
			float isSame = depth[k] >= depth[i] && depth[k] <= depth[i] * 1.06 + slack ? 1 : 0;
			together += isSame;
			sum += depth[k] * isSame;
		}
		if (together > 5.5)
			nearest = min(nearest, sum / together);
	}
	float distance = max((nearest < 1e8 ? nearest : depth[12]) * P.focus.scale, 1e-3);
	if (P.isGame)
		return clamp(distance * (1 + 0.6 * P.lens.fieldCurve * LensSpread(LensField(at - depthOffset, F))), P.focus.nearest, 100000);
	return clamp(1 / max(1 / distance - 2 * LensCurveBlur(at - depthOffset, P.lens, F) / P.blurStrength, 1e-5), P.focus.nearest, 100000);
}

/// While playing, everything closer than the first distance stays sharp and blurs fully from the second one on, in metres.
static const float LENS_GAME_SHARP = 4;
static const float LENS_GAME_SOFT = 7;
/// Part of the blur in front of the focus plane that is left while playing, so that things on the ground stay readable.
static const float LENS_GAME_FRONT = 0.6;

/// Part of the blur in front of the focus plane that is left at a depth.
float LensGameFront(float depth)
{
	return LENS_GAME_FRONT * smoothstep(LENS_GAME_SHARP, LENS_GAME_SOFT, depth);
}

/// Signed blur radius as a fraction of LENS_MAX_COC: negative in front of the focus plane, positive behind it.
float LensCoc(float depth, float2 uv, LensParams L, LensFrame F)
{
	if (!F.isGame)
	{
		float photo = F.blur * (1 - F.focusDistance / max(depth, 1e-3));
		photo *= F.isScene && photo < 0 ? LensGameFront(depth) : 1;
		return clamp((photo + LensCurveBlur(uv, L, F)) / LENS_MAX_COC, -1, 1);
	}
	float focus = F.focusDistance / (1 + 0.6 * L.fieldCurve * LensSpread(LensField(uv, F)));
	float coc = F.blur * (1 - focus / max(depth, 1e-3));
	if (coc < 0)
		coc *= LensGameFront(depth);
	return clamp(coc / LENS_MAX_COC, -1, 1);
}

/// Depth of a pixel and of the closest surface touching it. Upscalers and antialiasing leave the colour of a close
/// surface in pixels that carry the depth behind it.
float2 LensDepthPair(Texture2D<float4> depthTex, SamplerState pointClamp, float2 at, float2 texel)
{
	float centre = depthTex.SampleLevel(pointClamp, at, 0).x;
	float nearest = min(
		min(depthTex.SampleLevel(pointClamp, at + float2(texel.x, 0), 0).x, depthTex.SampleLevel(pointClamp, at - float2(texel.x, 0), 0).x),
		min(depthTex.SampleLevel(pointClamp, at + float2(0, texel.y), 0).x, depthTex.SampleLevel(pointClamp, at - float2(0, texel.y), 0).x));
	return float2(centre, min(centre, nearest));
}

/// x: blur of the pixel, where a pixel touching blurred foreground belongs to that foreground.
/// y: smaller of the blur of the pixel and of the closest surface touching it.
float2 LensCocPair(Texture2D<float4> depthTex, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, float ring, LensParams L, LensFrame F)
{
	float2 depth = LensDepthPair(depthTex, pointClamp, uv + depthOffset, ring / F.size) * depthScale;
	float own = LensCoc(depth.x, uv, L, F);
	float closest = LensCoc(depth.y, uv, L, F);
	return float2(closest * LENS_MAX_COC * F.size.y < -2 ? closest : own, closest);
}

/// The same as LensCocPair for everything up to two pixels around, without gaps through which a highlight on a sharp surface
/// could slip into the background whenever the antialiasing moves the depth.
float2 LensCocAround(Texture2D<float4> depthTex, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, float2 depthSize, LensParams L, LensFrame F)
{
	static const float2 quads[4] = { float2(1.5, 0.5), float2(-0.5, 1.5), float2(-1.5, -0.5), float2(0.5, -1.5) };
	float2 at = floor((uv + depthOffset) * depthSize) + 0.5;
	float centre = depthTex.SampleLevel(pointClamp, at / depthSize, 0).x;
	float nearest = centre;
	[unroll] for (int i = 0; i < 4; i++)
	{
		float4 depths = depthTex.Gather(pointClamp, (at + quads[i]) / depthSize);
		nearest = min(nearest, min(min(depths.x, depths.y), min(depths.z, depths.w)));
	}
	float own = LensCoc(centre * depthScale, uv, L, F);
	float closest = LensCoc(nearest * depthScale, uv, L, F);
	return float2(closest * LENS_MAX_COC * F.size.y < -2 ? closest : own, closest);
}

/// Marks our data in the tile passes, in the channel that holds the far radius in the original shader (never above 4).
/// Our far radius is added to it.
static const float LENS_TILE_MARK = 32;

bool LensIsOurTile(float farRadius)
{
	return farRadius > 8;
}

/// Nothing nearer than this is sky, in metres.
static const float LENS_SKY = 300;

/// Brightest channel on the display below which LensLight changes nothing, whatever the boost.
static const float LENS_BOOST_FROM = 0.83;

/// Light of a colour that the display clips.
static const float LENS_CLIPPED = 10;

/// How the light around a position is treated.
struct LensBoost
{
	/// Gives clipped lamps back the brightness they lost, only for small lamps out of focus.
	float gain;
	/// Limit for the light of a large sunlit surface, whose clipped grains would bleach all of it.
	float limit;
	/// Hue of a flame around, which its clipped core has lost, and how much of it the core gets.
	float3 hue;
	float tinted;
	/// The gain for the sky, which is no lamp: leaves in front of it must stay whole. The moon in the open night sky is one.
	float skyGain;
	/// Range of light over which a lamp starts to count as clipped.
	float2 white;
	/// Range of green against red over which it does. Wax, skin, flowers and walls in candle light clip in red alone.
	float2 yellow;
};

/// Hue of clipped light where candles light everything around.
static const float3 LENS_CANDLE = float3(1, 0.6, 0.16);

/// radius is the blur radius as a fraction of LENS_MAX_COC, metres the distance, isOpen
/// whether nothing covers the sky around. A gap between leaves gets back at most what the dark leaves in its blur disc take from it, so it cannot end brighter than the open sky.
LensBoost LensBoostAt(Texture2D<float4> sceneTex, SamplerState linearClamp, float2 uv, float radius, float metres, float brightest, float isOpen, LensParams L, LensFrame F)
{
	LensBoost B = { 0, 10, float3(1, 1, 1), 0, 0, float2(6.5, 9.8), float2(-1, 0) };
	if (radius * LENS_MAX_COC * F.size.y <= 1 || brightest < LENS_BOOST_FROM)
		return B;
	float2 aspect = float2(F.size.y / F.size.x, 1);
	float mean = 0, dark = 0, sky = 0, warm = 0, lit = 1e-3, cover = 0;
	const int taps = F.isMoving ? 5 : 16;
	const int far = F.isMoving ? 2 : 8;
	float3 average = 0, flame = 0, room = 1e-3;
	int i;
	[loop] for (i = 0; i < taps; i++)
	{
		float2 dir;
		sincos(i * LENS_GOLDEN_ANGLE, dir.y, dir.x);
		float3 display = saturate(sceneTex.SampleLevel(linearClamp, uv + dir * 0.05 * sqrt((i + 0.5) / taps) * aspect, 0).rgb);
		float v = LensLuma(display);
		average += display / taps;
		room += display / max(LensMax(display), 0.05) * smoothstep(0.9, 0.7, v);
		mean += v * v / taps;
		dark += smoothstep(0.55, 0.35, v) / taps;
		float2 inDisc = dir * radius * LENS_MAX_COC * sqrt((i + 0.5) / taps) * float2(1 / L.squeeze, 1) * aspect;
		cover += smoothstep(0.7, 0.85, LensLuma(sceneTex.SampleLevel(linearClamp, uv + inDisc, 0).rgb)) / taps;
	}
	[loop] for (i = 0; i < taps; i++)
	{
		float2 dir;
		sincos(i * LENS_GOLDEN_ANGLE + 1, dir.y, dir.x);
		float3 display = saturate(sceneTex.SampleLevel(linearClamp, uv + dir * 0.016 * (i + 0.5) / taps * aspect, 0).rgb);
		float w = smoothstep(0.55, 0.85, display.r) * smoothstep(0.12, 0.35, display.r - display.b);
		flame += pow(display, 2.2) * w;
		warm += w;
		lit += smoothstep(0.75, 0.95, display.r);
	}
	[loop] for (i = 0; i < far; i++)
	{
		float2 dir;
		sincos(i * LENS_GOLDEN_ANGLE, dir.y, dir.x);
		float3 display = sceneTex.SampleLevel(linearClamp, uv + dir * lerp(0.07, 0.14, (i + 0.5) / far) * aspect, 0).rgb;
		float v = LensLuma(display);
		sky += smoothstep(0.7, 0.85, v) / far;
		room += display / max(LensMax(display), 0.05) * smoothstep(0.9, 0.7, v);
	}
	float byCandle = smoothstep(0.35, 0.6, 1 - room.b / room.r) * smoothstep(0.08, 0.25, 1 - room.g / room.r);
	float isWarm = max(saturate(3 * warm / lit), byCandle);
	float full = 26 * lerp(pow(L.highlight, 2.6), L.highlight * L.highlight / (1 + 1.5 * cover), byCandle) * smoothstep(0.002, 0.007, radius * LENS_MAX_COC);
	float gap = (L.highlight + 0.5 * max(L.highlight - 0.5, 0)) * smoothstep(0.002, 0.007, radius * LENS_MAX_COC) * 0.45 * (1 / clamp(cover, 0.08, 1) - 1) * smoothstep(0.4, 0.2, cover) * smoothstep(0.6, 0.3, sky);
	float isSurface = smoothstep(0.3, 0.1, dark) * smoothstep(0.45, 0.6, mean) * smoothstep(0.96, 0.88, mean) * smoothstep(0.03, 0.09, average.r - average.b) * (metres < LENS_SKY ? 1 : 0);
	float darkFrom = lerp(0.5, 0.75, byCandle);
	B.gain = lerp(gap, full * smoothstep(darkFrom, darkFrom - 0.25, mean), isWarm);
	B.skyGain = B.gain - gap * (1 - isWarm) * (1 - isOpen * smoothstep(0.1, 0.04, mean));
	B.limit = lerp(10, max(2.8, 2 * LensMax(LensFromDisplay(average))), isSurface);
	B.hue = lerp(flame / max(LensMax(flame), 1e-4), LENS_CANDLE, byCandle);
	B.white = lerp(float2(1.6, 3), lerp(float2(6.5, 9.8), float2(3, 8), byCandle), isWarm);
	B.yellow = lerp(float2(-1, 0), float2(0.45, 0.75), byCandle);
	B.tinted = lerp(0.75, lerp(0.95, 0.5, cover), byCandle) * isWarm * smoothstep(darkFrom, darkFrom - 0.25, mean);
	return B;
}

/// Light of a display colour, with one factor for all channels.
float3 LensBoosted(float3 display, LensBoost B)
{
	float3 c = LensFromDisplay(display);
	float top = LensMax(c);
	float isYellow = smoothstep(B.yellow.x, B.yellow.y, c.g / max(c.r, 1e-3));
	c = lerp(c, max(top, 1e-3) * B.hue, B.tinted * isYellow * smoothstep(2, 7, top));
	return c * (1 + B.gain * isYellow * smoothstep(B.white.x, B.white.y, top)) * min(1, B.limit / max(top, 1e-3));
}

/// The same boost for light that belongs to the sky by the given share.
LensBoost LensBoostFor(float sky, LensBoost B)
{
	B.gain = lerp(B.gain, B.skyGain, sky);
	B.limit = lerp(B.limit, LENS_CLIPPED, sky);
	return B;
}

/// Light at a position of the image.
float3 LensLight(Texture2D<float4> sceneTex, SamplerState linearClamp, float2 uv, LensBoost B)
{
	return LensBoosted(sceneTex.SampleLevel(linearClamp, uv, 0).rgb, B);
}

/// Lamps for the flares are listed in the two topmost rows of the near layer: one block of the image per column while
/// they are searched, then sorted by strength. The rows are never read as image.
static const int LENS_LAMP_LINES = 9;
static const int LENS_LAMPS = 20;
static const int LENS_LAMP_ROWS = 2;

struct LensLamp
{
	/// Hue with the brightest channel at 1.
	float3 color;
	/// 0 to 1, more only for the sun.
	float strength;
	/// Position in the finished picture.
	float2 position;
	/// Blur radius as a fraction of the image height.
	float blur;
	/// Half height as a fraction of the image height.
	float size;
	/// 1 for an open flame, 0 for a lamp, a window or the sun.
	float flame;
	/// Light that reaches the lens, not limited like the strength. Tells a flame from its reflections.
	float power;
};

/// Square blocks: 16 x 9 for 16:9, 32 x 9 for 32:9. size is the frame or a layer. Both must give the same number although a layer
/// has a slightly different aspect, so the step between two numbers lies away from the usual ones: 21:9 gives 21.33 to 21.6.
int2 LensLampBlocks(float2 size)
{
	return int2(clamp((int)floor(LENS_LAMP_LINES * size.x / size.y + 0.3), 4, 40), LENS_LAMP_LINES);
}

/// The texel behind the last block carries the focus distance, so the composite need not measure it for every pixel.
bool LensIsLampTexel(int2 texel, float2 size)
{
	int2 blocks = LensLampBlocks(size);
	return texel.y < LENS_LAMP_ROWS && texel.x <= blocks.x * blocks.y;
}

float4 LensPackLamp(LensLamp lamp, int row)
{
	return row == 0 ? float4(lamp.color * (1 + min(lamp.power, 1000)), lamp.strength) : float4(lamp.position - 0.5, 10 * lamp.blur + floor(7 * lamp.flame + 0.5), lamp.size);
}

LensLamp LensLoadLamp(Texture2D<float4> nearTex, int column)
{
	float4 a = nearTex.Load(int3(column, 0, 0));
	float4 b = nearTex.Load(int3(column, 1, 0));
	float scale = max(LensMax(a.rgb), 1);
	LensLamp lamp = { a.rgb / scale, a.a, b.xy + 0.5, frac(b.z) / 10, b.w, floor(b.z) / 7, scale - 1 };
	return lamp;
}

/// Keeps reads of the near layer out of the rows of the lamp list.
float2 LensNearUv(float2 uv, float height)
{
	return float2(uv.x, max(uv.y, (LENS_LAMP_ROWS + 0.5) / height));
}

/// Light above the flare threshold.
float LensLampLight(float3 c, float cutoff)
{
	float excess = max(0.6 * LensLuma(c) + 0.4 * LensMax(c) - cutoff, 0);
	return excess * excess / (excess + 0.5 * cutoff);
}

/// Warm lamps are clipped in red long before they are bright. Only green shows whether a surface shines like a flame.
float LensLampTrust(float3 display)
{
	return lerp(0.25, 1, smoothstep(0.84, 0.97, max(display.g, display.b)));
}

/// Samples of the lamp search that are read at once. A few hundred texels do all of the search, so waiting for one sample
/// after the other would hold up the whole pass.
static const int LENS_TOGETHER = 7;
/// The same for the coarse pictures of the strong light, which read long rows.
static const int LENS_IN_A_ROW = 8;

bool LensIsInside(float2 at)
{
	return all(at >= 0) && all(at <= 1);
}

/// The card always draws blocks of two by two pixels together. side is 1 or -1, towards the other column and row of the block. Everything that decides
/// whether these run has to be the same for the whole block, and all four have to get there together: in a loop after equally many turns. Numbers read from 16 bit
/// textures come back exactly, so a choice made from them is the same for all.
float4 LensQuadSum(float4 v, float2 side)
{
	v += v + side.x * ddx_fine(v);
	return v + v + side.y * ddy_fine(v);
}

float4 LensQuadMost(float4 v, float2 side)
{
	v = max(v, v + side.x * ddx_fine(v));
	return max(v, v + side.y * ddy_fine(v));
}

/// x is 1 in daylight, 0 at night and in rooms lit by fire. Daylight leaves many grey things or a bright sky in the picture; a fire
/// close to the camera is just as bright, but everything around it is orange. The saturation slider, which nothing tells us, makes
/// that orange pale but leaves it even, and even colours in a dark picture are never daylight; a low sun colours a bright one just as
/// evenly. A picture without colour, or with one a strong white balance has burnt away, is judged by its brightness alone. y is what can be told of the saturation: less than 1 from the light
/// of a fire that has turned pale, more than 1 by day from pure colours, which nothing there has by itself. z is 1 when a pale
/// lamp must be such a fire. Every pixel of a block reads a quarter of the picture, so all four have to ask at once.
float4 LensSelDaylight(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, int2 texel, LensTone T)
{
	const int2 grid = int2(64, 36);
	const int count = grid.x * grid.y;
	float2 grey = 0;
	float4 colour = float4(0, 0, 1e-6, 0);
	float mean = 0, burnt = 0;
	float tilt = saturate(4 * LensMax(abs(T.balance - 1)));
	const int together = 8;
	int2 lane = texel & 1;
	[loop] for (int start = together * (lane.x + 2 * lane.y); start < count; start += 4 * together)
	{
		float4 read[together];
		int i;
		[unroll] for (i = 0; i < together; i++)
		{
			float2 at = (float2((start + i) % grid.x, (start + i) / grid.x) + 0.5) / grid;
			read[i] = float4(sceneTex.SampleLevel(linearClamp, at, 0).rgb, depthTex.SampleLevel(pointClamp, at + depthOffset, 0).x);
		}
		float3 plain[together];
		[unroll] for (i = 0; i < together; i++)
			plain[i] = saturate(read[i].rgb);
		LensPlainRow(plain, T, 0);
		[unroll] for (i = 0; i < together; i++)
		{
			float3 shown = saturate(read[i].rgb);
			float3 display = saturate(plain[i]);
			if (!T.isPlain)
				display *= smoothstep(0, 0.02, shown);
			float3 c = LensFromDisplay(display);
			float top = max(LensMax(c), 1e-4);
			float isLit = smoothstep(0.06, 0.1, LensLuma(c));
			float isSky = read[i].a * depthScale > LENS_SKY ? 1 : 0;
			float isClear = smoothstep(0.98, 0.94, display.g);
			float strong = 1 - min(c.r, min(c.g, c.b)) / top;
			grey += isLit * float2(smoothstep(0.35, 0.5, c.b / top) * isClear, isSky) / count;
			colour += isLit * isClear * float4(strong, strong * strong, 1, smoothstep(0.985, 0.998, strong));
			mean += min(c.g, 3) / count;
			burnt += isLit * tilt * smoothstep(0.975, 0.998, LensMax(shown));
		}
	}
	float2 side = 1 - 2 * lane;
	colour = LensQuadSum(colour, side);
	float4 more = LensQuadSum(float4(grey, mean, burnt), side);
	grey = more.xy;
	mean = more.z;
	burnt = more.w;
	float strength = colour.x / colour.z;
	float even = colour.x * colour.x / max(colour.y * colour.z, 1e-9);
	float hasColour = smoothstep(0.03, 0.1, strength) * smoothstep(0.5, 0.2, burnt / colour.z);
	float ceiling = pow(max(LensFromDisplay(LensPlain(1, T, 0)).g, 0.05), 0.4) * lerp(0.66, 1, smoothstep(0.3, 0.5, T.balance.z));
	float isFire = smoothstep(0.09, 0.06, mean / ceiling) * lerp(1, smoothstep(0.85, 0.92, even), hasColour);
	float day = saturate(1.5 * max(smoothstep(0.03, 0.12, grey.x) * (1 - isFire), smoothstep(0.02, 0.1, grey.y)));
	float pale = pow(clamp(strength / 0.5, 0.1, 1), smoothstep(0.81, 0.85, even) * hasColour * (1 - day));
	return float4(day, pale + 1.2 * day * smoothstep(0, 0.02, colour.w / colour.z) * (T.isPlain ? 1 : hasColour), smoothstep(0.85, 0.9, even + 0.05 * smoothstep(0.5, 0.35, strength)) * smoothstep(0.72, 0.6, strength) * hasColour * (1 - day), clamp(strength / 0.25, 0.3, 1));
}

/// The darkest things on a ring around a place, as shown on the display. Rings outside of the picture give white. What a white
/// balance has burnt out counts as colourless, or every pale wall would look lit by the sun.
float3 LensDarkest(Texture2D<float4> sceneTex, SamplerState linearClamp, float2 centre, float inner, float outer, float2 aspect, LensTone T)
{
	float guess = 1 - saturate(4 * LensMax(abs(T.balance - 1)));
	float4 sum = float4(1, 1, 1, 1) * 1e-3;
	[loop] for (int start = 0; start < 72; start += 8)
	{
		float2 at[8];
		float3 display[8];
		int i;
		[unroll] for (i = 0; i < 8; i++)
		{
			float2 dir;
			sincos((start + i) * LENS_GOLDEN_ANGLE, dir.y, dir.x);
			at[i] = centre + dir * lerp(inner, outer, sqrt((start + i + 0.5) / 72)) * aspect;
			display[i] = sceneTex.SampleLevel(linearClamp, at[i], 0).rgb;
		}
		[unroll] for (i = 0; i < 8; i++)
		{
			display[i] = saturate(LensPlain(display[i], T, guess));
			float v = max(LensLuma(display[i]), 0.05);
			sum += LensIsInside(at[i]) ? float4(display[i], 1) / (v * v * v * v * v * v) : 0;
		}
	}
	return sum.rgb / sum.a;
}

/// 1 when the clipped patch around centre is the sun behind leaves, over a roof or low over the trees. The game lays the
/// warm glow of the sun over the dark things around it, while things before a bright sky or cloud stay dark and cold. How
/// far out the glow shows depends on the size of the white patch, so it is summed over rings. glow is that sum.
float LensFindHiddenSun(Texture2D<float4> sceneTex, SamplerState linearClamp, inout float2 centre, out float glow, float2 saturation, LensFrame F)
{
	float2 aspect = float2(F.size.y / F.size.x, 1);
	float2 place = centre;
	float clipped = 0;
	glow = 0;
	int i;
	[loop] for (int turn = 0; turn < 5; turn++)
	{
		float3 sum = 0;
		clipped = 0;
		[loop] for (int start = 21; start < 20 * 21; start += LENS_TOGETHER)
		{
			float3 display[LENS_TOGETHER];
			[unroll] for (i = 0; i < LENS_TOGETHER; i++)
				display[i] = sceneTex.SampleLevel(linearClamp, place + (float2(start % 21 + i, start / 21) - 10) / 10 * 0.11 * aspect, 0).rgb;
			[unroll] for (i = 0; i < LENS_TOGETHER; i++)
			{
				display[i] = LensPlain(display[i], F.tone, 1);
				float2 offset = (float2(start % 21 + i, start / 21) - 10) / 10;
				float falloff = LensIsInside(place + offset * 0.11 * aspect) ? saturate(1 - dot(offset, offset)) : 0;
				float light = smoothstep(0.96, 0.995, min(display[i].r, min(display[i].g, display[i].b)));
				float warm = saturate(2.5 * (display[i].r - display[i].b)) * saturate(1.6 * display[i].g) * step(0.2 * display[i].r, display[i].b);
				sum += float3(offset, 1) * falloff * (light + 2 * warm);
				clipped += falloff > 0 && dot(offset, offset) < 0.09 ? light / 29 : 0;
			}
		}
		if (sum.z <= 0)
			return 0;
		place += sum.xy / sum.z * 0.11 * aspect;
	}
	static const float edges[8] = { 0.012, 0.022, 0.035, 0.052, 0.075, 0.105, 0.14, 0.19 };
	float warmest = 0, brightest = 0, darkest = 1;
	[loop] for (i = 0; i < 7; i++)
	{
		float3 dark = LensDarkest(sceneTex, linearClamp, place, edges[i], edges[i + 1], aspect, F.tone);
		float warmth = (dark.r - dark.b) / (max(saturation.x, 1) * saturation.y) * saturate((LensLuma(dark) - 0.12) / 0.15);
		glow += warmth;
		warmest = max(warmest, warmth);
		brightest = max(brightest, LensLuma(dark));
		darkest = min(darkest, LensLuma(dark));
	}
	float found = smoothstep(0.4, 0.5, glow) * smoothstep(0.2, 0.24, warmest) * smoothstep(0.18, 0.32, brightest - darkest);
	found *= smoothstep(0.25, 0.45, clipped);
	[branch] if (F.tone.stops > 0 && found > 0)
	{
		float lost = 0;
		[loop] for (i = 0; i < 48; i++)
		{
			float2 dir;
			sincos(i * LENS_GOLDEN_ANGLE, dir.y, dir.x);
			dir.y = -abs(dir.y);
			float3 shown = sceneTex.SampleLevel(linearClamp, saturate(place + dir * lerp(0.1, 0.25, (i + 0.5) / 48) * aspect), 0).rgb;
			shown = max(shown, LensGradeBack(shown, F.tone));
			lost += smoothstep(0.92, 0.96, min(shown.r, min(shown.g, shown.b))) / 48;
		}
		found *= smoothstep(0.9, 0.75, lost);
	}
	if (found <= 0)
		return 0;
	centre = place;
	float3 white = float3(0, 0, 0.02);
	[loop] for (int start = 21; start < 20 * 21; start += LENS_TOGETHER)
	{
		float3 display[LENS_TOGETHER];
		[unroll] for (i = 0; i < LENS_TOGETHER; i++)
			display[i] = sceneTex.SampleLevel(linearClamp, place + (float2(start % 21 + i, start / 21) - 10) / 10 * 0.055 * aspect, 0).rgb;
		[unroll] for (i = 0; i < LENS_TOGETHER; i++)
		{
			display[i] = LensPlain(display[i], F.tone, 1);
			float2 offset = (float2(start % 21 + i, start / 21) - 10) / 10;
			if (dot(offset, offset) < 1 && LensIsInside(place + offset * 0.055 * aspect))
				white += float3(offset, 1) * smoothstep(0.96, 0.995, min(display[i].r, min(display[i].g, display[i].b))) / 330;
		}
	}
	centre += white.xy / white.z * 0.055 * aspect;
	return found;
}

/// 1 when the clipped patch around centre is the sun, 0 for a bright sky or wall. Rays from the inside find where the white
/// ends: around the sun that is equally far in nearly all directions, with a smooth glow behind it. Moves centre to the
/// middle of the sun. The glow is drawn by the game, so its size says nothing about the sun.
/// A raised exposure burns out the sky as well; a large white patch then tells nothing about the place of the sun.
float LensFindSun(Texture2D<float4> sceneTex, SamplerState linearClamp, inout float2 centre, LensFrame F)
{
	const int rays = 24;
	const float white = 6;
	float2 aspect = float2(F.size.y / F.size.x, 1);
	float2 place = centre;
	float even = 0, crowd = 0;
	[loop] for (int turn = 0; turn < 4; turn++)
	{
		float2 sum = 0;
		float mean = 0, seen = 1e-3;
		float distances[24];
		int i;
		[loop] for (i = 0; i < rays; i++)
		{
			float2 dir;
			sincos((i + 0.5) * 2 * LENS_PI / rays, dir.y, dir.x);
			float last = 0, before = 10, distance = 0;
			float d = 0.004;
			bool isWhite = true;
			[loop] for (int start = 0; start < 22 && isWhite; start += LENS_TOGETHER)
			{
				float3 display[LENS_TOGETHER];
				float next = d;
				int k;
				[unroll] for (k = 0; k < LENS_TOGETHER; k++)
				{
					display[k] = sceneTex.SampleLevel(linearClamp, place + dir * next * aspect, 0).rgb;
					next *= 1.23;
				}
				[unroll] for (k = 0; k < LENS_TOGETHER; k++)
				{
					float v = LensMax(LensFromDisplay(LensPlain(display[k], F.tone, 1)));
					isWhite = isWhite && start + k < 22 && LensIsInside(place + dir * d * aspect);
					if (isWhite && v < white)
					{
						distance = lerp(last, d, saturate((before - white) / max(before - v, 1e-3)));
						isWhite = false;
					}
					last = d;
					before = v;
					d *= 1.23;
				}
			}
			distances[i] = distance;
			if (distance > 0)
			{
				sum += dir * distance;
				mean += distance;
				seen += 1;
			}
		}
		if (seen < 0.6 * rays)
			return 0;
		mean /= seen;
		float2 shift = 2 * sum / seen;
		if (turn < 3)
		{
			place += shift * aspect;
			continue;
		}
		[loop] for (int start = 0; start < rays; start += 6)
		{
			float3 beside[6], beyond[6];
			[unroll] for (i = 0; i < 6; i++)
			{
				float2 dir;
				sincos((start + i + 0.5) * 2 * LENS_PI / rays, dir.y, dir.x);
				beside[i] = sceneTex.SampleLevel(linearClamp, place + dir * mean * 1.5 * aspect, 0).rgb;
				beyond[i] = sceneTex.SampleLevel(linearClamp, place + dir * mean * 2.4 * aspect, 0).rgb;
			}
			[unroll] for (i = 0; i < 6; i++)
			{
				if (distances[start + i] <= 0)
					continue;
				bool isEven = abs(distances[start + i] / mean - 1) < 0.25;
				float v = LensMax(LensFromDisplay(LensPlain(beside[i], F.tone, 1)));
				float further = LensMax(LensFromDisplay(LensPlain(beyond[i], F.tone, 1)));
				crowd += further > white ? 1 / seen : 0;
				even += isEven && v > 0.6 && v < white && v > 0.98 * further ? 1 / seen : 0;
			}
		}
		even *= mean > 0.014 && mean < (F.tone.stops > 0 ? 0.15 : 0.35) ? 1 : 0;
	}
	float needed = lerp(0.5, 0.62, smoothstep(0.02, 0.1, crowd)) + (F.tone.isPlain ? 0 : 0.3);
	if (even < needed || crowd > 0.3)
		return 0;
	centre = place;
	return smoothstep(needed - 0.01, needed + 0.03, even);
}

/// Finds the lamp of one image block, which the photo needs only for the sun: in a dark picture there is none to be found. How well its light fills an ellipse tells a bulb, a window or the sun from a ragged
/// flame. Warm lamps with a pale edge are glints on metal. By day only the sun and clearly warm lamps count. A high
/// threshold leaves little of a lamp above it, so part of that loss is made up for in the strength. Every search climbs to
/// the centre of gravity of its lamp with a window that adapts to its size, so a lamp is found at the same place from all
/// blocks it touches; the block that holds the place keeps it, on a border both do.
/// Metal has a wide sheen around its glints, a flame ends sharply. A gilded rim in the light of a fire has the colour and size of a flame but far less light on its area, and is not
/// scattered like a flame among its sparks. Windows and lit walls are large without being flames and give only a hint. The sun needs daylight: a fire at night lights only a small part of the picture. Under a very cold white balance a cloud looks like the sun, so its flare fades.
LensLamp LensFindLamp(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp,
	float depthScale, float2 depthOffset, int column, float4 about, LensParams L, LensFrame F)
{
	LensLamp lamp = (LensLamp)0;
	if (L.flareGain <= 0)
		return lamp;
	int2 blocks = LensLampBlocks(F.size);
	float2 block = float2(column % blocks.x, column / blocks.x);
	float2 aspect = float2(F.size.y / F.size.x, 1);
	float frame = 0, daylit = 0;
	int i;
	[loop] for (int probe = 0; probe < 16; probe++)
	{
		float3 display[6];
		[unroll] for (i = 0; i < 6; i++)
			display[i] = sceneTex.SampleLevel(linearClamp, (float2(probe % 2 * 6 + i, probe / 2) + 0.5) / float2(12, 8), 0).rgb;
		[unroll] for (i = 0; i < 6; i++)
		{
			float v = LensLuma(LensFromDisplay(LensPlain(display[i], F.tone, 1)));
			frame += min(v, 3) / 96;
			daylit += v > 0.1 ? 1.0 / 96 : 0;
		}
	}
	[branch] if (frame <= 0.05 || daylit <= 0.12)
		return lamp;
	float cutoff = min(0.71 + 60 * max(frame - 0.04, 0), 8.5);

	int side = F.isMoving ? 18 : 26;
	float3 place = 0;
	float2 squares = 0;
	[loop] for (int line_ = 0; line_ < side; line_++)
		[loop] for (int start = 0; start < side; start += LENS_TOGETHER)
		{
			float3 display[LENS_TOGETHER];
			[unroll] for (i = 0; i < LENS_TOGETHER; i++)
				display[i] = sceneTex.SampleLevel(linearClamp, (block + (float2(start + i, line_) + 0.5) / side) / blocks, 0).rgb;
			[unroll] for (i = 0; i < LENS_TOGETHER; i++)
			{
				display[i] = LensPlain(display[i], F.tone, 1);
				float2 at = (block + (float2(start + i, line_) + 0.5) / side) / blocks;
				float light = start + i < side ? LensLampLight(LensFromDisplay(display[i]), cutoff) * LensLampTrust(display[i]) : 0;
				place += float3(at, 1) * light;
				squares += at * at * light;
			}
		}
	if (place.z <= 0)
		return lamp;
	float2 centre = place.xy / place.z;
	float2 first = centre;
	float2 width = sqrt(max(squares / place.z - centre * centre, 0)) / aspect;

	const float farthest = 0.11;
	float reach = clamp(4 * max(width.x, width.y), 0.03, farthest);
	const int middle = F.isMoving ? 7 : 10;
	side = 2 * middle + 1;
	[loop] for (int turn = 0; turn < 14; turn++)
	{
		place = 0;
		squares = 0;
		[loop] for (int start = 21; start < (side - 1) * 21; start += LENS_TOGETHER)
		{
			if (start % 21 >= side)
				continue;
			float3 display[LENS_TOGETHER];
			[unroll] for (i = 0; i < LENS_TOGETHER; i++)
				display[i] = sceneTex.SampleLevel(linearClamp, centre + (float2(start % 21 + i, start / 21) - middle) / middle * reach * aspect, 0).rgb;
			[unroll] for (i = 0; i < LENS_TOGETHER; i++)
			{
				display[i] = LensPlain(display[i], F.tone, 1);
				float2 offset = (float2(start % 21 + i, start / 21) - middle) / middle;
				float falloff = LensIsInside(centre + offset * reach * aspect) ? saturate(1 - dot(offset, offset)) : 0;
				float light = falloff * LensLampLight(LensFromDisplay(display[i]), cutoff) * LensLampTrust(display[i]);
				place += float3(offset, 1) * light;
				squares += offset * offset * light;
			}
		}
		if (place.z <= 0)
			return lamp;
		float2 moved = place.xy / place.z;
		width = sqrt(max(squares / place.z - moved * moved, 0));
		centre += moved * reach * aspect;
		float next = clamp(4 * max(width.x, width.y) * reach, 0.03, farthest);
		bool isStill = dot(moved, moved) < 1e-5 && abs(next - reach) < 0.04 * reach;
		reach = lerp(reach, next, 0.8);
		if (isStill)
			break;
	}
	float day = smoothstep(0.08, 0.2, frame);
	float sun = 0, whole = 0, glow = 0;
	[branch] if (frame > 0.05 && daylit > 0.12)
	{
		float2 lampCentre = centre;
		whole = LensFindSun(sceneTex, linearClamp, centre, F);
		float2 round_ = centre;
		centre = first;
		sun = LensFindHiddenSun(sceneTex, linearClamp, centre, glow, about.yw, F);
		if (whole > sun)
		{
			sun = whole;
			centre = round_;
		}
		float farthestDepth = 0;
		[loop] for (i = 0; i < 24; i++)
		{
			float2 dir;
			sincos(i * LENS_GOLDEN_ANGLE, dir.y, dir.x);
			float2 at = saturate(centre + dir * 0.03 * sqrt((i + 0.5) / 24) * aspect);
			float isWhite = smoothstep(0.93, 0.98, LensMax(LensPlain(sceneTex.SampleLevel(linearClamp, at, 0).rgb, F.tone, 1)));
			farthestDepth = max(farthestDepth, isWhite * depthTex.SampleLevel(pointClamp, at + depthOffset, 0).x * depthScale);
		}
		sun *= farthestDepth > LENS_SKY ? smoothstep(0.12, 0.18, daylit) : 0;
		if (!F.tone.isPlain)
			sun *= smoothstep(0.39, 0.47, F.tone.balance.z);
		if (sun <= 0)
			centre = lampCentre;
	}
	float2 inBlock = centre * blocks - block;
	if (any(inBlock < -0.03) || any(inBlock > 1.03))
		return lamp;

	float outside = 0, around = 0, seen = 1e-3;
	[loop] for (int next_ = 0; next_ < 200; next_ += 8)
	{
		float2 at[8];
		float3 display[8];
		[unroll] for (i = 0; i < 8; i++)
		{
			float2 dir;
			sincos((next_ + i) * LENS_GOLDEN_ANGLE, dir.y, dir.x);
			at[i] = centre + dir * farthest * lerp(1, 1.6, sqrt((next_ + i + 0.5) / 200)) * aspect;
			display[i] = sceneTex.SampleLevel(linearClamp, at[i], 0).rgb;
		}
		[unroll] for (i = 0; i < 8; i++)
		{
			display[i] = LensPlain(display[i], F.tone, 1);
			float3 c = LensFromDisplay(display[i]);
			float v = LensLuma(c);
			float isSeen = LensIsInside(at[i]) ? 1 : 0;
			outside += LensLampLight(c, cutoff) * LensLampTrust(display[i]) * isSeen;
			around += v * v * v * v * isSeen;
			seen += isSeen;
		}
	}
	outside *= LENS_PI * 1.56 * farthest * farthest / seen;
	around /= seen;

	float3 hue = 0, spread = 0;
	float inside = 0, unclipped = 0, lit = 0, bright = 0, white = 0, shiny = 0, halfLit = 0, fullLit = 1e-3, edge = 0, edges = 1e-3;
	float brightest = LensLampLight(10, cutoff);
	const int fine = F.isMoving ? 9 : 14;
	side = 2 * fine + 1;
	const int parts = F.isMoving ? 4 : 6;
	[loop] for (int part = 0; part < parts * side; part++)
	{
		float2 offset[5];
		float3 display[5];
		float4 green[5];
		int k;
		[unroll] for (i = 0; i < 5; i++)
		{
			offset[i] = (float2(part % parts * 5 + i, part / parts) - fine) / fine;
			display[i] = sceneTex.SampleLevel(linearClamp, centre + offset[i] * reach * aspect, 0).rgb;
		}
		[unroll] for (i = 0; i < 5; i++)
		{
			display[i] = LensPlain(display[i], F.tone, 1);
			green[i] = 1;
		}
		[loop] for (i = 0; i < 5; i++)
		{
			[branch] if (display[i].g > 0.9)
			{
				float3 beside[4];
				[unroll] for (k = 0; k < 4; k++)
					beside[k] = sceneTex.SampleLevel(linearClamp, centre + offset[i] * reach * aspect + 0.0032 * (k < 2 ? float2(k * 2 - 1, 0) : float2(0, k * 2 - 5)) * aspect, 0).rgb;
				[unroll] for (k = 0; k < 4; k++)
					green[i][k] = LensPlain(beside[k], F.tone, 1).g;
			}
		}
		[unroll] for (i = 0; i < 5; i++)
		{
			if (dot(offset[i], offset[i]) > 1 || !LensIsInside(centre + offset[i] * reach * aspect))
				continue;
			float3 c = LensFromDisplay(display[i]);
			float light = LensLampLight(c, cutoff);
			lit += light > 0.12 * brightest ? 1 : 0;
			light *= LensLampTrust(display[i]);
			inside += light;
			spread += light * float3(offset[i] * offset[i], offset[i].x * offset[i].y);
			float top = LensMax(display[i]);
			bright += smoothstep(0.9, 0.96, top);
			shiny += smoothstep(0.94, 0.99, display[i].g);
			halfLit += smoothstep(0.3, 0.4, display[i].g) * smoothstep(0.9, 0.8, display[i].g);
			fullLit += smoothstep(0.87, 0.93, display[i].g);
			[unroll] for (k = 0; k < 4; k++)
			{
				float isOutside = smoothstep(0.9, 0.84, green[i][k]);
				edge += isOutside * green[i][k];
				edges += isOutside;
			}
			white += smoothstep(0.94, 0.99, min(display[i].r, display[i].g)) + smoothstep(0.86, 0.94, min(display[i].r, min(display[i].g, display[i].b)));
			float room = saturate(1.05 - LensLuma(display[i]));
			float w = smoothstep(lerp(0.7, 0.9, saturate(5 * frame)), 0.97, top) * room * room * room + 1e-4 * light;
			hue += c / max(LensMax(c), 1e-4) * w;
			unclipped += w;
		}
	}
	spread /= max(inside, 1e-6);
	inside *= reach * reach / (fine * fine);
	float flux = inside * sqrt(8.9 / brightest);
	hue /= max(unclipped, 1e-9);
	hue /= max(LensMax(hue), 1e-4);
	lamp.color = hue;
	lamp.size = 2 * sqrt(spread.y) * reach;
	float fullness = lit / (fine * fine * 4 * LENS_PI * sqrt(max(spread.x * spread.y - spread.z * spread.z, 1e-7)));
	float warmth = smoothstep(0.55, 0.25, hue.b);
	float tiny = smoothstep(0.02, 0.01, lamp.size) * smoothstep(0.05, 0.02, frame);
	float upright = smoothstep(1.45, 1.85, sqrt(spread.y / max(spread.x, 1e-7)));
	float ragged = max(max(smoothstep(0.97, 0.86, fullness), upright), tiny);
	float core = smoothstep(0.36, 0.46, white / max(bright, 1e-3));
	lamp.flame = warmth * max(ragged, core * smoothstep(0.26, 0.19, hue.b)) * (1 - sun);
	float sheen = halfLit / fullLit;
	float glint = warmth * smoothstep(0.215, 0.255, hue.b) * smoothstep(1.5, 2.4, sheen) * smoothstep(0.85, 1.05, fullness) * smoothstep(0.045, 0.035, lamp.size) * (1 - sun);
	float scattered = smoothstep(0.38, 0.27, fullness) * smoothstep(0.05, 0.038, lamp.size);
	float mail = smoothstep(0.24, 0.14, fullness) * smoothstep(0.1, 0.14, hue.b) * smoothstep(6, 12, sheen);
	float metal = warmth * max(smoothstep(0.55, 0.61, edge / edges + clamp(hue.b - 0.1, 0, 0.1)) * smoothstep(1.8, 2.6, sheen) * smoothstep(0.1, 0.18, fullness), mail) * (1 - sun);
	float burns = lerp(1, max(max(core, 0.8 * smoothstep(0.024, 0.016, lamp.size)), max(0.85 * scattered, smoothstep(2.4, 1.6, sheen))), warmth * smoothstep(0.02, 0.1, shiny / max(bright, 1e-3)) * (1 - sun));

	float lightFrame = smoothstep(0.02, 0.06, frame);
	float doubt = max(lightFrame * smoothstep(0.27, 0.33, hue.b + 0.1 * lightFrame * smoothstep(0.022, 0.015, lamp.size)), day * smoothstep(0.85, 0.6, fullness));
	float isPane = (1 - lamp.flame) * (1 - sun) * smoothstep(0.018, 0.03, lamp.size);
	float density = 1000 * flux / max(lamp.size * lamp.size, 1e-6);
	float isTrim = lamp.flame * smoothstep(0.028, 0.04, lamp.size) * smoothstep(3500, 1800, density) * smoothstep(4.5, 6.5, sheen) * (1 - scattered);
	burns *= (1 - 0.95 * isPane) * (1 - 0.9 * isTrim) * (1 - 0.95 * metal);
	lamp.power = 1000 * flux * burns * (1 - 0.88 * glint);
	float isolation = saturate(1.35 - 1.6 * outside / max(inside, 1e-7)) * saturate(1.5 - 0.5 * sqrt(sqrt(around)));
	isolation = max(isolation, lamp.flame * core * (1 - day));
	float strength = isolation * burns * 1.08 * pow(max(flux, 1e-9), 0.17) * flux / (flux + 1e-4) * (1 - 0.88 * glint) * (1 - doubt);
	lamp.strength = lerp(strength * lerp(1, smoothstep(0.44, 0.62, strength), day), 5.5 + 2.5 * smoothstep(0.15, 0.8, glow), sun);
	lamp.size = lerp(lamp.size, 0.01, sun);
	lamp.position = LensUnwarp(centre, L.distortion, F);
	float depth = depthTex.SampleLevel(pointClamp, centre + depthOffset, 0).x * depthScale;
	lamp.blur = abs(LensCoc(depth, centre, L, F)) * LENS_MAX_COC;
	return lamp;
}

/// What the first pass writes into the lamp rows. third is vDofParamsFocus1.z, which no later pass gets, about what LensSelDaylight says.
float4 LensLampRows(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp,
	float depthScale, float2 depthOffset, int2 texel, float third, float4 about, LensParams L, LensFrame F)
{
	int2 blocks = LensLampBlocks(F.size);
	[branch] if (texel.x == blocks.x * blocks.y)
	{
		if (texel.y > 0)
			return LensPackThird(third);
		return float4(min(F.focusDistance, 60000), about.x, 0, 0);
	}
	return LensPackLamp(LensFindLamp(sceneTex, depthTex, linearClamp, pointClamp, depthScale, depthOffset, texel.x, about, L, F), texel.y);
}

/// The focus distance the first pass has measured.
float LensStoredFocus(Texture2D<float4> nearResult, LensPhoto P)
{
	return P.focus.metres > 0 ? P.focus.metres : nearResult.Load(int3(LENS_LAMPS, 0, 0)).x;
}

/// The same while the lamps are not sorted yet.
float LensMeasuredFocus(Texture2D<float4> nearTex, float2 layerSize, LensPhoto P)
{
	int2 blocks = LensLampBlocks(layerSize);
	return P.focus.metres > 0 ? P.focus.metres : nearTex.Load(int3(blocks.x * blocks.y, 0, 0)).x;
}

/// The third number of the script as the first pass has got it.
float LensStoredThird(Texture2D<float4> nearResult)
{
	return LensUnpackThird(nearResult.Load(int3(LENS_LAMPS, 1, 0)));
}

/// Lamp of a block next to the most powerful one of the picture. Reflections and sparks have a small part of its light.
LensLamp LensLoadRival(Texture2D<float4> nearTex, int column, float power)
{
	LensLamp lamp = LensLoadLamp(nearTex, column);
	lamp.strength *= lamp.strength > 1 ? 1 : smoothstep(0.012, 0.07, lamp.power / max(power, 1e-4));
	return lamp;
}

/// Place of the sun. Behind leaves several blocks see a part of it, equally sure; the middle of them stays put while the
/// camera moves, the best of them changes from picture to picture.
float2 LensSunPlace(Texture2D<float4> nearTex, int columns)
{
	float3 sum = float3(0, 0, 1e-6);
	[loop] for (int i = 0; i < columns; i++)
	{
		LensLamp lamp = LensLoadLamp(nearTex, i);
		float sure = max(lamp.strength - 1, 0);
		sum += sure * sure * float3(lamp.position, 1);
	}
	return sum.xy / sum.z;
}

/// Sorts the found lamps by strength and drops doubles, which leave gaps in the list. Behind the list: the focus distance
/// and how many places to look at, and below them the third number of the script.
float4 LensSortLamps(Texture2D<float4> nearTex, int2 texel, float2 layerSize)
{
	int2 blocks = LensLampBlocks(layerSize);
	int columns = blocks.x * blocks.y;
	if (texel.x > LENS_LAMPS)
		return 0;
	[branch] if (texel.x == LENS_LAMPS && texel.y > 0)
		return nearTex.Load(int3(columns, 1, 0));
	if (texel.x == LENS_LAMPS)
	{
		float places = 0;
		[loop] for (int n = 0; n < columns; n++)
			places += LensLoadLamp(nearTex, n).strength < 0.02 ? 0 : 1;
		return float4(nearTex.Load(int3(columns, 0, 0)).x, places, nearTex.Load(int3(columns, 0, 0)).y, 0);
	}
	float power = 0;
	[loop] for (int m = 0; m < columns; m++)
	{
		LensLamp any_ = LensLoadLamp(nearTex, m);
		power = max(power, any_.strength < 0.02 || any_.strength > 1 ? 0 : any_.power);
	}
	[loop] for (int i = 0; i < columns; i++)
	{
		LensLamp lamp = LensLoadRival(nearTex, i, power);
		if (lamp.strength < 0.02)
			continue;
		int rank = 0;
		[loop] for (int k = 0; k < columns; k++)
		{
			LensLamp other = LensLoadRival(nearTex, k, power);
			bool isStronger = other.strength > lamp.strength || (other.strength == lamp.strength && k < i);
			if (k == i || !isStronger || other.strength < 0.02)
				continue;
			bool isDouble = length((other.position - lamp.position) * float2(layerSize.x / layerSize.y, 1)) < 0.035 + 1.2 * other.size * other.flame || min(lamp.strength, other.strength) > 1;
			rank += isDouble ? 1000 : 1;
		}
		if (rank == texel.x)
		{
			if (lamp.strength > 1)
				lamp.position = LensSunPlace(nearTex, columns);
			return LensPackLamp(lamp, texel.y);
		}
	}
	return 0;
}

/// Most lines of the glow grid.
static const int LENS_GLOW_LINES = 24;
/// Light at which the glass starts to glow. White paper in the sun stays below, a clipped highlight is 10.
static const float LENS_GLOW_CUTOFF = 2.5;
/// The same light as a display value.
static const float LENS_GLOW_LEAST = 0.89;
/// Share of the picture filled with strong light at which the glow is halved, so a bright sky does not wash out the day.
static const float LENS_GLOW_CROWD = 0.012;
/// Share of the light that spreads over the picture and that stays as a warm rim close to the edge of the light.
static const float2 LENS_GLOW_SHARE = float2(0.15, 0.045);
/// Light above which an edge gets the warm rim. A bright sky passes, a sunlit wall does not.
static const float LENS_GLOW_RIM_CUTOFF = 1.2;
/// Reach of the warm rim in picture heights.
static const float LENS_GLOW_RIM = 0.013;

/// The lamp rows are wider than the lamp list. The free texels behind it carry a coarse picture of the strong light.
struct LensGlowGrid
{
	int2 cells;
	int first;
};

LensGlowGrid LensGlowGridOf(float2 layerSize)
{
	int2 blocks = LensLampBlocks(layerSize);
	float aspect = layerSize.x / layerSize.y;
	LensGlowGrid G;
	G.first = blocks.x * blocks.y + 1;
	int free = (int)layerSize.x - G.first;
	int pairs = clamp((int)sqrt(free / (2 * aspect)), 1, LENS_GLOW_LINES / 2);
	G.cells = int2(min((int)ceil(2 * pairs * aspect), free / pairs), 2 * pairs);
	return G;
}

bool LensIsGlowTexel(int2 texel, float2 layerSize)
{
	[branch] if (texel.y >= LENS_LAMP_ROWS)
		return false;
	LensGlowGrid G = LensGlowGridOf(layerSize);
	int column = texel.x - G.first;
	return column >= 0 && column < G.cells.x * G.cells.y / LENS_LAMP_ROWS;
}

int2 LensGlowCell(int2 texel, LensGlowGrid G)
{
	int column = texel.x - G.first;
	return int2(column % G.cells.x, LENS_LAMP_ROWS * (column / G.cells.x) + texel.y);
}

int2 LensGlowTexel(int2 cell, LensGlowGrid G)
{
	return int2(G.first + cell.x + cell.y / LENS_LAMP_ROWS * G.cells.x, cell.y % LENS_LAMP_ROWS);
}

/// Strong part of the light with its hue; a is its brightness. A surface clipped in red alone counts little.
float4 LensStrongLight(float3 c)
{
	float top = LensMax(c);
	float green = max(c.g, c.b) * 1.1 / (1 + top);
	float light = LensLampLight(c, LENS_GLOW_CUTOFF) * lerp(0.25, 1, smoothstep(0.4, 0.8, green));
	return float4(c * (light / max(top, 1e-3)), light);
}

/// Strong light of one cell. Neighbouring cells overlap, so a lamp glides from one to the next when the camera moves. Reads that
/// lie two pixels apart miss none, so a tiny one does not flicker either.
float4 LensGlowSource(Texture2D<float4> sceneTex, SamplerState linearClamp, int2 texel, float2 layerSize, LensFrame F)
{
	LensGlowGrid G = LensGlowGridOf(layerSize);
	float2 cell = LensGlowCell(texel, G) + 0.5;
	int2 side = clamp((int2)ceil(F.size / G.cells), 4, 96);
	float4 sum = 0;
	float2 spacing = 2.0 / side;
	[loop] for (int y = 0; y < side.y; y++)
	{
		[loop] for (int start = 0; start < side.x; start += LENS_IN_A_ROW)
		{
			float3 display[LENS_IN_A_ROW];
			int i;
			float top = 0;
			[unroll] for (i = 0; i < LENS_IN_A_ROW; i++)
			{
				display[i] = sceneTex.SampleLevel(linearClamp, (cell + (float2(start + i, y) + 0.5) * spacing - 1) / G.cells, 0).rgb;
				top = max(top, LensMax(display[i]));
			}
			[branch] if (top > LENS_GLOW_LEAST)
				[unroll] for (i = 0; i < LENS_IN_A_ROW; i++)
				{
					float2 offset = (float2(start + i, y) + 0.5) * spacing - 1;
					float2 at = (cell + offset) / G.cells;
					if (start + i < side.x && LensMax(display[i]) > LENS_GLOW_LEAST && all(saturate(at) == at))
						sum += (1 - abs(offset.x)) * (1 - abs(offset.y)) * LensStrongLight(LensFromDisplay(display[i]));
				}
		}
	}
	return sum * 4 / (side.x * side.y);
}

/// Spreads the strong light of all cells: a soft core and a long faint tail. a is 1 where
/// strong light is close enough for a rim.
float4 LensGlowSpread(Texture2D<float4> nearTex, int2 texel, float2 layerSize)
{
	LensGlowGrid G = LensGlowGridOf(layerSize);
	int2 cell = LensGlowCell(texel, G);
	int count = G.cells.x * G.cells.y;
	float aspect = layerSize.x / layerSize.y;
	const float core = 0.032;
	const float tail = 0.12;
	float3 sum = 0;
	float crowd = 0, close = 0;
	float2 size = float2(aspect, 1) / G.cells;
	[loop] for (int y = 0; y < G.cells.y; y++)
	{
		int2 start = LensGlowTexel(int2(0, y), G);
		[loop] for (int x = 0; x < G.cells.x; x++)
		{
			float4 light = nearTex.Load(int3(start.x + x, start.y, 0));
			[branch] if (light.a > 0)
			{
				float2 d = float2(int2(x, y) - cell);
				close = all(abs(d) <= 1) ? 1 : close;
				d *= size;
				float r2 = dot(d, d);
				float far = 1 + r2 / (tail * tail);
				sum += light.rgb * (0.6 * exp(-0.5 * r2 / (core * core)) / (core * core) + 0.4 / (far * sqrt(far) * tail * tail));
				crowd += light.a;
			}
		}
	}
	float held = 1 / (1 + crowd / count / LENS_GLOW_CROWD);
	return float4(sum * aspect / (2 * LENS_PI * count) * held, close);
}

float2 LensTap(int i, int taps)
{
	float r = sqrt((i + 0.5) / taps);
	float a = i * LENS_GOLDEN_ANGLE;
	float2 dir;
	sincos(a, dir.y, dir.x);
	return dir * r;
}

/// Whether a displayed colour is as bright as the core of a flame.
bool LensIsHot(float3 display)
{
	return display.r > 0.92 && LensLuma(display) > 0.72;
}

/// Whether a pixel next to the core of a flame belongs to the flame.
bool LensIsInFlame(Texture2D<float4> sceneTex, SamplerState linearClamp, float2 uv)
{
	float3 display = sceneTex.SampleLevel(linearClamp, uv, 0).rgb;
	return display.r > 0.8 && LensLuma(display) > 0.5;
}

/// Whether the surface at uv with the blur radius c glows like wax under a flame. Something dark there only hides the foot of a flame further back.
bool LensIsLitWax(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, float c, LensParams L, LensFrame F)
{
	float4 sum = 0;
	[loop] for (int k = -2; k <= 2; k++)
	{
		float2 at = uv + float2(0.005 * k * F.size.y / F.size.x, 0);
		if (LensCoc(depthTex.SampleLevel(pointClamp, at + depthOffset, 0).x * depthScale, at, L, F) < 0.7 * c)
			sum += float4(sceneTex.SampleLevel(linearClamp, at, 0).rgb, 1);
	}
	float3 display = sum.rgb / max(sum.a, 1);
	return LensLuma(display) > 0.33 && display.r - display.b > 0.2;
}

/// Blur radius in pixels from which the half resolution foreground draws a surface. Below it LensRimAt draws at full resolution.
static const float LENS_LAYER_FROM = 2.2;

/// How far from its bright core a flame still tints the picture, as a fraction of the image height.
static const float LENS_FLAME_RIM = 0.008;

/// Flames write no depth, so on their own they would get the blur of the wall behind them. This follows the bright core at uv
/// down to what it burns on. x is the signed blur radius found there, 0 without a flame in front of the focus plane, y how much of the
/// surroundings of uv the core fills, 0 to 1. Only something narrow, dark on both sides, white in one place and yellow in another counts as a flame.
float2 LensFlame(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, LensParams L, LensFrame F)
{
	const int around = 16;
	float2 aspect = float2(F.size.y / F.size.x, 1);
	float share = 0;
	float2 core = 0;
	int i;
	[loop] for (int start = 0; start < around; start += 4)
	{
		float3 display[4];
		[unroll] for (i = 0; i < 4; i++)
			display[i] = sceneTex.SampleLevel(linearClamp, uv + LensTap(start + i, around) * LENS_FLAME_RIM * aspect, 0).rgb;
		[unroll] for (i = 0; i < 4; i++)
		{
			float isHot = LensIsHot(display[i]) ? 1 : 0;
			core += isHot * (uv + LensTap(start + i, around) * LENS_FLAME_RIM * aspect);
			share += isHot;
		}
	}
	if (share <= 0)
		return 0;
	core /= share;
	[loop] for (i = 0; i < 2; i++)
	{
		float x = 0.004;
		[loop] while (x < 0.14 && LensIsHot(sceneTex.SampleLevel(linearClamp, core + float2(i ? x : -x, 0) * aspect, 0).rgb))
			x = x * 1.25 + 0.003;
		if (x >= 0.14)
			return 0;
	}
	const float row = 0.008;
	float closest = 0, yellow = 0, white = 0;
	int rows = 0;
	[loop] for (i = 0; i < 2; i++)
	{
		float2 at = core;
		int missed = 0;
		[loop] for (int n = 0; n < 48 && missed < 3; n++)
		{
			at.y += i ? row : -row;
			float hot = 0, x = 0;
			[loop] for (int k = -2; k <= 2; k++)
			{
				float aside = 0.005 * k * abs(k);
				float3 display = sceneTex.SampleLevel(linearClamp, at + float2(aside, 0) * aspect, 0).rgb;
				if (missed == 0 && LensIsHot(display))
				{
					hot += 1;
					x += aside;
					yellow = max(yellow, display.r - display.b);
					white = max(white, display.b);
				}
			}
			if (hot > 0)
			{
				at.x += x / hot * aspect.x;
				rows++;
			}
			else
				missed++;
			if (!i)
				continue;
			float c = LensCoc(depthTex.SampleLevel(pointClamp, at + depthOffset, 0).x * depthScale, at, L, F);
			[branch] if (missed > 0 && c * LENS_MAX_COC * F.size.y < -2 && !LensIsLitWax(sceneTex, depthTex, linearClamp, pointClamp, depthScale, depthOffset, at, c, L, F))
				return 0;
			closest = min(closest, c);
		}
	}
	bool isFlame = rows >= 4 && yellow > 0.35 && white > 0.8 && closest * LENS_MAX_COC * F.size.y < -LENS_LAYER_FROM;
	return isFlame ? float2(closest, share / around) : 0;
}

/// A light source as the flare elements see it. Lengths are in picture heights.
struct LensFlareLamp
{
	/// From the optical axis in the finished picture, y down.
	float2 place;
	/// Hue with the brightest channel at 1.
	float3 color;
	/// Half height of the lit area.
	float size;
	/// Blur radius of the lamp, to be added to size: a blurred lamp gives a wider and softer flare.
	float blur;
	/// How strongly the lamp drives its flare, 0 to 1.
	float level;
	/// Part of the flares this lamp gets among all of them, 0 to 1.2.
	float share;
	/// The flashlight does not fade at the edge of the frame.
	bool isTorch;
};

/// Lamps for the flare elements. The free texels behind the glow grid carry a second coarse picture: how much of each cell is
/// burnt out, and where in the cell. The second pass moves every cell to the lamp it belongs to, the third one lists the lamps
/// in the same place.
static const int LENS_SEL_LINES = 24;
/// Behind them, in the last columns of the lamp rows, sit the sources of the haze for lamps cut by the frame or just outside it:
/// five along the top, five along the bottom, three on the left and three on the right.
static const int LENS_BURST_COLUMNS = 8;
/// Most lamps the third pass keeps apart. The weakest are dropped. Larger local arrays leave the registers and slow down every
/// pixel of the pass, also while playing.
static const int LENS_SEL_MOST = 31;
/// Radius in picture heights in which burnt out cells belong to one lamp, the largest radius for a lamp close to the camera, and
/// the part of that circle its light fills.
static const float3 LENS_SEL_CIRCLE = float3(0.06, 0.9, 0.16);

struct LensSelGrid
{
	int2 cells;
	int first;
};

/// Burnt out part of the picture around a place.
struct LensSelSpot
{
	/// In picture heights.
	float2 place;
	/// In squared picture heights.
	float area;
	/// Blue over red of the rim: 0.05 for a candle, 1 for a white lamp.
	float hue;
	float blur;
};

LensSelGrid LensSelGridOf(float2 layerSize)
{
	LensGlowGrid glow = LensGlowGridOf(layerSize);
	float aspect = layerSize.x / layerSize.y;
	LensSelGrid G;
	G.first = glow.first + glow.cells.x * glow.cells.y / LENS_LAMP_ROWS;
	int free = max(((int)layerSize.x - LENS_BURST_COLUMNS - G.first) * LENS_LAMP_ROWS, 1);
	int lines = clamp((int)(sqrt(free / aspect) - 0.5), 1, LENS_SEL_LINES);
	G.cells = int2(min((int)ceil(lines * aspect), free / lines), lines);
	return G;
}

bool LensSelIsTexel(int2 texel, float2 layerSize)
{
	[branch] if (texel.y >= LENS_LAMP_ROWS)
		return false;
	return texel.x >= LensSelGridOf(layerSize).first && texel.x < (int)layerSize.x - LENS_BURST_COLUMNS;
}

/// Hue, how sure it is, and blur in one 16 bit channel: 96, 8 and 40 steps.
float LensSelPack(float hue, float sure, float blur)
{
	uint3 steps = (uint3)round(saturate(float3(sqrt(hue / 2), sure, sqrt(blur / LENS_MAX_COC))) * float3(95, 7, 39));
	return f16tof32(1024 + steps.x + 96 * (steps.y + 8 * steps.z));
}

float3 LensSelUnpack(float code)
{
	uint steps = max(f32tof16(code), 1024) - 1024;
	float3 v = float3(steps % 96, steps / 96 % 8, steps / 768) / float3(95, 7, 39);
	return float3(2 * v.x * v.x, v.y, v.z * v.z * LENS_MAX_COC);
}

/// Hue of a pixel as blue over red, times its weight, and the weight: the bright rim of a lamp tells its colour, the white core and
/// the dark things around do not.
float2 LensSelHue(float3 display)
{
	float room = saturate(1.05 - LensLuma(display));
	float3 c = LensFromDisplay(display);
	float kind = min(c.b / max(c.r, 1e-3), 2);
	return smoothstep(0.85, 0.95, LensMax(display)) * room * room * room * pow(0.03 + abs(1 - kind), 2) * float2(kind, 1);
}

/// Blue over red before the saturation was changed. Green lies between the two.
float LensSelRichHue(float hue, float saturation)
{
	float luma = LensLuma(float3(1, 0.65 + 0.35 * hue, hue));
	float2 rich = max(luma + (float2(1, hue) - luma) / saturation, 0.02);
	return abs(saturation - 1) > 0.05 ? min(rich.y / rich.x, 2) : hue;
}

/// First pass, one cell: middle of its burnt out pixels in cells from the middle of the cell, their share of the cell, and hue
/// and blur. Neighbouring cells overlap and their weights add up to 1, so a lamp that moves on hands its light over
/// without a loss, and every cell it touches knows its exact place. Green tells flames from the wax and the metal they light.
/// By day the sky does not count and the rest has to be whiter.
float4 LensSelCell(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp,
	float depthScale, float2 depthOffset, int2 texel, float2 layerSize, float4 about, LensParams L, LensFrame F)
{
	LensSelGrid G = LensSelGridOf(layerSize);
	int index = (texel.x - G.first) * LENS_LAMP_ROWS + texel.y;
	int2 cell = int2(index % G.cells.x, index / G.cells.x);
	[branch] if (cell.y >= G.cells.y || L.flare.strength <= 0)
		return 0;
	int2 from = max((int2)ceil((cell - 0.5) * F.size / G.cells / 2), 0);
	int2 to = min((int2)floor((cell + 1.5) * F.size / G.cells / 2), (int2)(F.size / 2));
	float4 night = 0, daytime = 0;
	float2 nightHue = 0, dayHue = 0;
	[loop] for (int y = from.y; y <= to.y; y++)
	{
		[loop] for (int start = from.x; start <= to.x; start += LENS_IN_A_ROW)
		{
			float4 read[LENS_IN_A_ROW];
			int i;
			uint bright = 0;
			[unroll] for (i = 0; i < LENS_IN_A_ROW; i++)
				read[i] = float4(sceneTex.SampleLevel(linearClamp, float2(start + i, y) * 2 / F.size, 0).rgb, 0);
			float3 plain[LENS_IN_A_ROW];
			[unroll] for (i = 0; i < LENS_IN_A_ROW; i++)
				plain[i] = read[i].rgb;
			LensPlainRow(plain, F.tone, 1, true);
			[unroll] for (i = 0; i < LENS_IN_A_ROW; i++)
				bright |= start + i <= to.x && LensMax(saturate(plain[i])) > 0.82 ? 1u << i : 0;
			[branch] if (bright == 0)
				continue;
			[unroll] for (i = 0; i < LENS_IN_A_ROW; i++)
				read[i].a = depthTex.SampleLevel(pointClamp, float2(start + i, y) * 2 / F.size + depthOffset, 0).x;
			[loop] for (i = 0; i < LENS_IN_A_ROW; i++)
			{
				[branch] if ((bright >> i & 1) == 0)
					continue;
				float2 at = float2(start + i, y) * 2 / F.size;
				float3 shown = read[i].rgb;
				float3 display = saturate(plain[i]);
				float2 offset = at * G.cells - cell - 0.5;
				float2 tent = saturate(1 - max(cell == 0 ? offset : abs(offset), cell == G.cells - 1 ? -offset : offset));
				float weight = tent.x * tent.y;
				nightHue += weight * LensSelHue(display);
				[branch] if (!F.tone.isPlain)
					dayHue += weight * LensSelHue(saturate(LensPlain(shown, F.tone, 0)));
				float light = weight * smoothstep(0.82, 0.96, display.g);
				[branch] if (light > 0)
				{
					float depth = max(read[i].a * depthScale, 0.05);
					float4 lit = float4(offset, 1, 1 / depth);
					night += light * lit;
					daytime += depth > LENS_SKY ? 0 : weight * smoothstep(0.92, 0.99, display.g) * lit;
				}
			}
		}
	}
	[branch] if (night.z <= 0)
		return 0;
	float4 sum = lerp(night, daytime, about.x);
	float2 found = F.tone.isPlain ? nightHue : lerp(nightHue, dayHue, about.x);
	float hue = found.y > 0 ? LensSelRichHue(found.x / found.y, about.y) : 1;
	hue = lerp(hue, min(hue, 0.3), smoothstep(0.36, 0.46, hue) * about.z);
	hue = lerp(hue, max(hue, 1), smoothstep(0.36, 0.46, hue) * saturate(log2(LENS_FILM_WHITE / max(LensToneBack(1, F.tone).g, 0.01))));
	[branch] if (sum.z <= 0)
		return 0;
	float2 middle = sum.xy / sum.z;
	float2 cellSize = F.size / G.cells;
	float blur = abs(LensCoc(sum.z / max(sum.w, 1e-6), (cell + 0.5 + middle) / G.cells, L, F)) * LENS_MAX_COC;
	return float4(middle, sum.z * 4 / (cellSize.x * cellSize.y), LensSelPack(hue, 60 * found.y / sum.z, blur));
}

float4 LensSelRead(Texture2D<float4> nearTex, int2 cell, LensSelGrid G)
{
	int index = cell.y * G.cells.x + cell.x;
	return nearTex.Load(int3(G.first + index / LENS_LAMP_ROWS, index % LENS_LAMP_ROWS, 0));
}

/// What lies in a circle. filled is the part of it that is burnt out, moved leads to the middle of the light.
LensSelSpot LensSelLook(Texture2D<float4> nearTex, float2 place, float radius, LensSelGrid G, float aspect, out float2 moved, out float filled)
{
	float2 size = float2(aspect, 1) / G.cells;
	int2 from = clamp((int2)floor((place - radius) / size - 1), 0, G.cells - 1);
	int2 to = clamp((int2)floor((place + radius) / size + 1), 0, G.cells - 1);
	float4 sum = float4(0, 0, 0, 1e-9);
	float2 hue = float2(1, 1) * 1e-7;
	LensSelSpot spot = (LensSelSpot)0;
	[loop] for (int y = from.y; y <= to.y; y++)
	{
		[loop] for (int x = from.x; x <= to.x; x++)
		{
			float4 light = LensSelRead(nearTex, int2(x, y), G);
			[branch] if (light.b > 0)
			{
				float2 away = (int2(x, y) + 0.5 + light.xy) * size - place;
				float inside = saturate(1 - dot(away, away) / (radius * radius));
				float amount = light.b * size.x * size.y;
				float3 kind = LensSelUnpack(light.a);
				sum += inside * inside * amount * float4(away, kind.z, 1);
				hue += inside * amount * (kind.y + 0.01) * float2(kind.x, 1);
				spot.area += amount * smoothstep(0, 0.6, inside);
			}
		}
	}
	moved = sum.xy / sum.w;
	filled = sum.w / (LENS_PI / 3 * radius * radius);
	spot.place = place;
	spot.hue = hue.x / hue.y;
	spot.blur = sum.z / sum.w;
	return spot;
}

/// The lamp a cell belongs to. A small lamp stays where the cell has seen it. In a lamp that fills its circle, the cells
/// climb to the middle of all its light, with a circle that grows until it holds the whole lamp.
LensSelSpot LensSelFollow(Texture2D<float4> nearTex, float2 place, LensSelGrid G, float aspect)
{
	float2 moved;
	float filled, radius = LENS_SEL_CIRCLE.x;
	LensSelSpot near = LensSelLook(nearTex, place, radius, G, aspect, moved, filled);
	float isLarge = smoothstep(0.15, 0.4, filled);
	[branch] if (isLarge <= 0)
		return near;
	LensSelSpot whole = near;
	[loop] for (int turn = 0; turn < 7; turn++)
	{
		float next = clamp(radius * sqrt(filled / LENS_SEL_CIRCLE.z), LENS_SEL_CIRCLE.x, LENS_SEL_CIRCLE.y);
		radius = next;
		whole = LensSelLook(nearTex, whole.place + moved, radius, G, aspect, moved, filled);
	}
	near.place = lerp(near.place, whole.place, isLarge);
	near.area = lerp(near.area, whole.area, isLarge);
	near.hue = lerp(near.hue, whole.hue, isLarge);
	near.blur = lerp(near.blur, whole.blur, isLarge);
	return near;
}

/// Half height of the lit area.
float LensSelSize(LensSelSpot spot)
{
	return 0.8 * sqrt(spot.area);
}

/// Light of a lamp for its size. By day only fire and the sun count, and no fire as small as an orange petal in the sun. A large pale area is something the sun shines on, and a large
/// white one a window, which gives no more light when it fills the picture.
float LensSelPower(LensSelSpot spot, float day)
{
	float size = LensSelSize(spot);
	float fire = lerp(0.35, 0.8, smoothstep(0.012, 0.05, size));
	float power = lerp(fire, 0.9, smoothstep(0.3, 0.8, spot.hue)) * lerp(1, 0.8 * smoothstep(0.2, 0.12, spot.hue) * smoothstep(0.01, 0.025, size), day);
	power *= 1 - smoothstep(0.03, 0.08, size) * smoothstep(0.36, 0.46, spot.hue) * smoothstep(0.95, 0.85, spot.hue);
	return power * lerp(1, pow(0.03 / max(size, 0.03), 1.2), smoothstep(0.85, 0.95, spot.hue));
}

bool LensSelIsSame(LensSelSpot a, LensSelSpot b)
{
	return length(a.place - b.place) < 0.01 + 0.1 * sqrt(max(a.area, b.area));
}

LensSelSpot LensSelMerge(LensSelSpot a, LensSelSpot b)
{
	float share = b.area / (a.area + b.area);
	a.place = lerp(a.place, b.place, share);
	a.hue = lerp(a.hue, b.hue, share);
	a.blur = lerp(a.blur, b.blur, share);
	a.area += b.area;
	return a;
}

/// Order in the list.
float LensSelWeight(LensSelSpot spot, float day)
{
	return LensSelPower(spot, day) * spot.area;
}

uint2 LensSelStore(LensSelSpot spot)
{
	uint2 place = (uint2)round(saturate(spot.place / 8 + 0.5) * 65535);
	uint2 kind = (uint2)round(saturate(float2(spot.hue / 2, spot.blur / LENS_MAX_COC)) * float2(1023, 63));
	return uint2(place.x | place.y << 16, f32tof16(spot.area) | kind.x << 16 | kind.y << 26);
}

LensSelSpot LensSelFetch(uint2 stored)
{
	LensSelSpot spot;
	spot.place = (float2(stored.x & 65535, stored.x >> 16) / 65535 - 0.5) * 8;
	spot.area = f16tof32(stored.y & 65535);
	spot.hue = (stored.y >> 16 & 1023) / 1023.0 * 2;
	spot.blur = (stored.y >> 26) / 63.0 * LENS_MAX_COC;
	return spot;
}

/// How strongly a lamp drives its flare, 0 to 1. Only smooth ramps: a lamp must never appear or vanish between two pictures,
/// and a closer lamp never gives less.
float LensSelLevel(float power, float size, float sensitivity)
{
	float light = power * pow(max(size, 1e-4) / 0.01, 1.2) * exp2(5 * sensitivity - 2.5);
	return light / (1 + light);
}

/// Part of the flares for one lamp. crowd is what the list says about all of them: x the level of the leading lamps, y a divisor
/// that grows with their number, so that equal lamps share the light and a much weaker one stays quiet.
float LensSelShare(float level, float counts, float2 crowd)
{
	return counts * pow(min(level / crowd.x, 1.2), 1.6) / crowd.y;
}

/// Added share of the sun. Its level ends near that of a torch, but it shines against a bright sky.
static const float LENS_SEL_SUN = 1.5;

/// The flashlight as a lamp. It needs no lamp in the picture and does not fade at the edge of the frame.
LensFlareLamp LensSelTorch(LensFlareSettings S, float2 aspect)
{
	LensFlareLamp torch = (LensFlareLamp)0;
	torch.place = 0.5 * S.torchPlace * aspect;
	torch.color = S.torchColor;
	torch.size = 0.035;
	torch.level = LensSelLevel(0.9 * S.torch, torch.size, S.sensitivity);
	torch.share = saturate(0.9 * S.torch);
	torch.isTorch = true;
	return torch;
}

/// Second pass, one cell: place of its lamp in picture heights from the middle, burnt out part of the cell, hue and blur.
float4 LensSelJoin(Texture2D<float4> nearTex, int2 texel, float2 layerSize)
{
	LensSelGrid G = LensSelGridOf(layerSize);
	int index = (texel.x - G.first) * LENS_LAMP_ROWS + texel.y;
	int2 cell = int2(index % G.cells.x, index / G.cells.x);
	[branch] if (cell.y >= G.cells.y)
		return 0;
	float4 light = LensSelRead(nearTex, cell, G);
	[branch] if (light.b <= 0)
		return 0;
	float aspect = layerSize.x / layerSize.y;
	LensSelSpot spot = LensSelFollow(nearTex, (cell + 0.5 + light.xy) * float2(aspect, 1) / G.cells, G, aspect);
	return float4(spot.place - 0.5 * float2(aspect, 1), light.b, LensSelPack(spot.hue, 0, spot.blur));
}

/// Third pass: the lamps, the ones with most light first, with level in place of the power and share in place of the strength.
/// Behind them their number and what LensSelShare needs. Lamps so close together that their cells overlap share their light.
float4 LensSelList(Texture2D<float4> nearTex, int2 texel, float2 layerSize, LensParams L, LensFrame F)
{
	LensSelGrid G = LensSelGridOf(layerSize);
	int column = texel.x - G.first;
	[branch] if (column > LENS_LAMPS || L.flare.strength <= 0)
		return 0;
	float aspect = layerSize.x / layerSize.y;
	float day = nearTex.Load(int3(LENS_LAMPS, 0, 0)).z;
	uint2 spots[LENS_SEL_MOST];
	int count = 0, i, k;
	[loop] for (i = 0; i < G.cells.x * G.cells.y; i++)
	{
		float4 light = LensSelRead(nearTex, int2(i % G.cells.x, i / G.cells.x), G);
		if (light.b <= 0)
			continue;
		LensSelSpot spot;
		float3 kind = LensSelUnpack(light.a);
		spot.place = light.xy;
		spot.area = light.b * aspect / (G.cells.x * G.cells.y);
		spot.hue = kind.x;
		spot.blur = kind.z;
		int same = -1;
		[loop] for (k = 0; k < count && same < 0; k++)
			same = LensSelIsSame(LensSelFetch(spots[k]), spot) ? k : -1;
		float weight = LensSelWeight(spot, day);
		if (same >= 0)
			spots[same] = LensSelStore(LensSelMerge(LensSelFetch(spots[same]), spot));
		else if (weight > 0 && count < LENS_SEL_MOST)
			spots[count++] = LensSelStore(spot);
		else if (weight > 0)
		{
			float2 weakest = float2(-1, weight);
			[loop] for (k = 0; k < count; k++)
			{
				float other = LensSelWeight(LensSelFetch(spots[k]), day);
				weakest = other < weakest.y ? float2(k, other) : weakest;
			}
			if (weakest.x >= 0)
				spots[(int)weakest.x] = LensSelStore(spot);
		}
	}
	[loop] for (i = 1; i < count; i++)
	{
		[loop] for (k = 0; k < i; k++)
		{
			LensSelSpot one = LensSelFetch(spots[k]), two = LensSelFetch(spots[i]);
			if (one.area <= 0 || two.area <= 0 || !LensSelIsSame(one, two))
				continue;
			spots[k] = LensSelStore(LensSelMerge(one, two));
			spots[i] = 0;
		}
	}

	LensLamp chosen = (LensLamp)0;
	float2 levels = 1e-6, leaders = 1e-6;
	LensLamp sun = LensLoadLamp(nearTex, 0);
	float isSun = saturate((sun.strength - 1) / 4.5);
	int hasSun = isSun > 0 ? 1 : 0;
	[loop] for (i = -hasSun; i < count; i++)
	{
		LensLamp lamp = (LensLamp)0;
		int rank = 0;
		if (i < 0)
		{
			lamp = sun;
			lamp.strength = 1;
			lamp.power = 8 * isSun;
			lamp.size = 0.01;
		}
		else
		{
			LensSelSpot spot = LensSelFetch(spots[i]);
			if (spot.area <= 0)
				continue;
			float weight = LensSelWeight(spot, day), around = 0;
			rank = hasSun;
			[loop] for (k = 0; k < count; k++)
			{
				LensSelSpot other = LensSelFetch(spots[k]);
				float2 away = other.place - spot.place;
				float reach = clamp(sqrt(max(other.area, spot.area) * 3 / (LENS_PI * LENS_SEL_CIRCLE.z)), LENS_SEL_CIRCLE.x, LENS_SEL_CIRCLE.y);
				around += other.area * smoothstep(0, 0.6, 1 - dot(away, away) / (reach * reach));
				float rival = LensSelWeight(other, day);
				rank += k != i && (rival > weight || (rival == weight && k < i)) ? 1 : 0;
			}
			if (rank >= LENS_LAMPS)
				continue;
			lamp.strength = spot.area / around;
			spot.area = around;
			lamp.size = LensSelSize(spot);
			lamp.color = float3(1, lerp(0.3, 1, pow(saturate(spot.hue), 0.7)), max(spot.hue, 0.12));
			lamp.color /= LensMax(lamp.color);
			lamp.power = LensSelPower(spot, day);
			lamp.position = LensUnwarp(spot.place / float2(aspect, 1) + 0.5, L.distortion, F);
			lamp.blur = min(spot.blur, 0.099);
		}
		float2 inside = (0.5 - abs(lamp.position - 0.5)) * float2(aspect, 1);
		float level = LensSelLevel(lamp.power * smoothstep(-0.02, 0.15, min(inside.x, inside.y)), lamp.size, L.flare.sensitivity);
		levels += lamp.strength * float2(level, level * level);
		leaders += lamp.strength * pow(level, 4) * float2(level, 1);
		lamp.power = level;
		if (rank == column)
			chosen = lamp;
	}
	[branch] if (L.flare.torch > 0)
	{
		LensFlareLamp torch = LensSelTorch(L.flare, float2(aspect, 1));
		levels += torch.share * float2(torch.level, torch.level * torch.level);
		leaders += torch.share * pow(torch.level, 4) * float2(torch.level, 1);
	}
	float2 crowd = float2(leaders.x / leaders.y, 1 + 0.14 * max(levels.x * levels.x / levels.y - 1, 0));
	[branch] if (column == LENS_LAMPS)
		return float4(min(count + hasSun, LENS_LAMPS), crowd, 0);
	if (chosen.strength <= 0)
		return 0;
	chosen.strength = LensSelShare(chosen.power, chosen.strength, crowd) * (column == 0 ? 1 + LENS_SEL_SUN * isSun : 1);
	return LensPackLamp(chosen, texel.y);
}

/// A lamp of the list as the flare elements want it.
LensFlareLamp LensSelLoad(Texture2D<float4> nearResult, int column, float2 aspect)
{
	LensLamp found = LensLoadLamp(nearResult, column);
	LensFlareLamp lamp = (LensFlareLamp)0;
	lamp.place = (found.position - 0.5) * aspect;
	lamp.color = found.color;
	lamp.size = found.size;
	lamp.blur = found.blur;
	lamp.level = found.power;
	lamp.share = found.strength;
	return lamp;
}

/// How far a displayed colour belongs to a flame or its soft edge, 0 to 1: x by its warm colour, y as the white core of one.
float2 LensBurns(float3 display)
{
	float warmth = display.r - display.b;
	float hot = smoothstep(0.86, 0.94, display.r) * smoothstep(0.66, 0.76, LensLuma(display));
	return float2(max(smoothstep(0.35, 0.65, display.r) * smoothstep(0.08, 0.25, warmth), hot * smoothstep(0.03, 0.09, warmth)), hot);
}

/// How far a displayed colour is that of the sharp flame that LensSharpFlame found.
float LensHeld(float2 held, float3 display)
{
	float2 burns = held * LensBurns(display);
	return max(burns.x, burns.y);
}

/// Blur radius in pixels up to which a thing counts as sharp.
static const float LENS_SHARP_TO = 2.2;

/// Where the thing a flame burns on is searched, in picture heights: half width and half height of the area, and how far its middle lies below the flame.
static const float3 LENS_FLAME_FOOT = float3(0.055, 0.095, 0.035);

/// How far the flame at uv burns on something sharp, 0 to 1: x for its warm colours, y for a white core, which a bright sky around could be as well.
/// Such a flame stays sharp although it has the depth of what lies behind it. Three things are counted, each over many places, so that
/// a depth moved by a part of a pixel changes nothing: flame colours without a depth of their own close by, few of them in the
/// wider surroundings, and something hot, warm and in focus below. What only hides the foot of a fire further back is dark. Sunlit walls and
/// straw have similar colours: no orange rim, by day no white core, a depth hardly behind the focus, or everything around them is bright as well. Only a sky that is not warm may be.
float2 LensSharpFlame(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, LensParams L, LensFrame F)
{
	const int close = 32, wide = 24, solid = 64, below = 800;
	float2 aspect = float2(F.size.y / F.size.x, 1);
	float maxPx = LENS_MAX_COC * F.size.y;
	float flame = 0, orange = 0, core = 0, spread = 0, white = 0, foot = 0, around = 0;
	int i;
	int first = LensBurns(sceneTex.SampleLevel(linearClamp, uv, 0).rgb).x > 0 ? close : 12;
	[loop] for (int start = 0; start < close && (start < first || flame > 0); start += 4)
	{
		float2 place[4];
		float3 display[4];
		[unroll] for (i = 0; i < 4; i++)
		{
			int n = (start + i) * 5 % close;
			float2 dir;
			sincos(n * LENS_GOLDEN_ANGLE, dir.y, dir.x);
			place[i] = uv + dir * 0.035 * (n + 0.5) / close * aspect;
			display[i] = sceneTex.SampleLevel(linearClamp, place[i], 0).rgb;
		}
		[unroll] for (i = 0; i < 4; i++)
		{
			float warm = smoothstep(0.75, 0.85, display[i].r) * smoothstep(0.08, 0.16, display[i].r - display[i].b);
			core += smoothstep(0.96, 0.99, display[i].r) * smoothstep(0.9, 0.95, LensLuma(display[i]));
			[branch] if (warm > 0)
			{
				float4 metres = depthTex.Gather(pointClamp, place[i] + depthOffset) * depthScale;
				float closest = min(min(metres.x, metres.y), min(metres.z, metres.w));
				orange += warm * smoothstep(0.28, 0.4, display[i].r - display[i].b);
				flame += warm * smoothstep(1.3, 1.8, closest / F.focusDistance) * smoothstep(LENS_SHARP_TO, 2 * LENS_SHARP_TO, LensCoc(closest, place[i], L, F) * maxPx);
			}
		}
	}
	flame = smoothstep(1, 3, flame) * smoothstep(0, 1, orange);
	if (flame <= 0)
		return 0;
	[loop] for (i = 0; i < wide; i++)
	{
		float2 place = uv + LensTap(i, wide) * 0.2 * aspect;
		float3 display = sceneTex.SampleLevel(linearClamp, place, 0).rgb;
		float2 burns = LensBurns(display);
		spread += smoothstep(0.75, 0.85, display.r) * smoothstep(0.08, 0.16, display.r - display.b) / wide;
		white += burns.y * smoothstep(0.08, 0.03, display.r - display.b) / wide;
		bool isSky = depthTex.SampleLevel(pointClamp, place + depthOffset, 0).x * depthScale >= LENS_SKY;
		around += LensLuma(display) * (isSky ? smoothstep(0.02, 0.08, display.r - display.b) : 1) / wide;
	}
	flame *= smoothstep(0.45, 0.3, spread) * smoothstep(0.36, 0.24, around) * max(smoothstep(0.16, 0.1, around), smoothstep(1, 2.5, core));
	if (flame <= 0)
		return 0;
	float inFocus = 0;
	[loop] for (i = 0; i < solid && inFocus < 1; i++)
	{
		float2 place = uv + (LensTap(i * 23 % solid, solid) * LENS_FLAME_FOOT.xy + float2(0, LENS_FLAME_FOOT.z)) * aspect;
		float4 metres = depthTex.Gather(pointClamp, place + depthOffset) * depthScale;
		inFocus += smoothstep(LENS_SHARP_TO, 1.2, abs(LensCoc(min(min(metres.x, metres.y), min(metres.z, metres.w)), place, L, F)) * maxPx);
	}
	flame *= smoothstep(0, 1, inFocus);
	if (flame <= 0)
		return 0;
	float2 depthSize;
	depthTex.GetDimensions(depthSize.x, depthSize.y);
	[loop] for (i = 0; i < below && foot < 1; i++)
	{
		float2 place = uv + (LensTap(i * 303 % below, below) * LENS_FLAME_FOOT.xy + float2(0, LENS_FLAME_FOOT.z)) * aspect;
		place = (floor((place + depthOffset) * depthSize) + 0.5) / depthSize - depthOffset;
		float3 display = sceneTex.SampleLevel(linearClamp, place, 0).rgb;
		float lit = smoothstep(0.9, 0.96, display.r) * smoothstep(0.82, 0.86, LensLuma(display)) * smoothstep(0.06, 0.14, display.r - display.b) * smoothstep(0.55, 0.45, display.r - display.b);
		[branch] if (lit > 0)
			foot += lit * smoothstep(LENS_SHARP_TO, 1.2, abs(LensCoc(depthTex.SampleLevel(pointClamp, place + depthOffset, 0).x * depthScale, place, L, F)) * maxPx);
	}
	flame *= smoothstep(0.2, 1, foot);
	return flame * float2(1, smoothstep(0.12, 0.04, white));
}

/// LensSharpFlame for a finished pixel: nothing is searched where no colour of a flame lies within reach, a distance in uv, or where the pixel is in focus itself.
float2 LensSharpFlameAt(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, float2 reach, LensParams L, LensFrame F)
{
	float4 metres = depthTex.Gather(pointClamp, uv + depthOffset) * depthScale;
	if (LensCoc(max(max(metres.x, metres.y), max(metres.z, metres.w)), uv, L, F) * LENS_MAX_COC * F.size.y < 0.5)
		return 0;
	float2 burns = 0;
	[unroll] for (int i = -1; i <= 1; i++)
		burns += LensBurns(sceneTex.SampleLevel(linearClamp, uv + i * reach, 0).rgb);
	[branch] if (burns.x + burns.y <= 0)
		return 0;
	return LensSharpFlame(sceneTex, depthTex, linearClamp, pointClamp, depthScale, depthOffset, uv, L, F);
}

struct LensLayers
{
	/// Foreground: rgb is premultiplied by a, a is the blur radius as a fraction of LENS_MAX_COC, 0 where there is none.
	float4 nearLayer;
	/// Everything else: rgb is premultiplied by a, a is the blur radius or LENS_IN_FOCUS, 0 where only foreground is visible.
	float4 farLayer;
	float radius;
};

/// Light as the screen shows it, 0 to 1. Outlines are mixed like this, as antialiasing does; mixed as light, a clipped sky
/// would outshine every soft or antialiased edge in front of it.
float3 LensToScreenLight(float3 c)
{
	c = max(c, 0);
	return c * (1.1 / (1 + LensMax(c)));
}

float3 LensFromScreenLight(float3 c)
{
	return c / max(1.1 - LensMax(c), 0.02);
}

/// Distances between which light in the background starts to count as sky, in metres. Lamps are closer.
/// From the third one on, nothing covers the sky.
static const float3 LENS_SKY_FROM = float3(100, LENS_SKY, 2000);

/// Blur radii at these distances.
float3 LensSkyRadii(float2 uv, LensParams L, LensFrame F)
{
	return float3(LensCoc(LENS_SKY_FROM.x, uv, L, F), LensCoc(LENS_SKY_FROM.y, uv, L, F), LensCoc(LENS_SKY_FROM.z, uv, L, F));
}

/// 0 where only sky lies, such as around the moon, 1 as soon as something covers a small part of it. radius is the mean blur radius.
float LensSkyCovered(float radius, float3 radii)
{
	return saturate((radii.z - radius) / max(0.14 * (radii.z - radii.x), 1e-5));
}

/// What lies around a place in the background. The depth moves by parts of a pixel in every picture, so leaves and holes finer than
/// a pixel come and go in it, while the picture itself stands still. Only means over many depth texels are used, and the colour
/// tells which of the two a pixel shows.
struct LensBackdrop
{
	/// 1 where sky lies in the wider surroundings, however little of it, 0 where it is dark: a bright place is a lamp then.
	float hasSky;
	/// Share of the sky close by.
	float share;
	/// Mean blur radius of the sky and of what stands in front of it.
	float skyRadius;
	float radius;
	/// Screen light of the darkest place close by and of the brightest one in the wider surroundings.
	float darkest;
	float skyLight;
	/// LensBlueness of the sky. Low at sunset.
	float skyBlue;
};

/// Blue of a displayed colour over its red, at most 1: below it the colour is warm.
float LensBlueness(float3 display)
{
	return min(display.b / max(display.r, 1e-3), 1);
}

/// How far a displayed colour can be that of a sky as blue as skyBlue, 0 to 1. Leaves and grass in the sun are warmer than the sky, they stay lights of their own.
float LensIsSkyColour(float3 display, float skyBlue)
{
	return smoothstep(0.74, 0.88, LensBlueness(display) / skyBlue);
}

/// Half width of the surroundings searched for sky, in picture heights.
static const float LENS_BACKDROP = 0.14;

/// How far a place with the blur radius own belongs to the background around it, 0 to 1.
float LensIsBackdrop(float own, LensBackdrop B, float maxPx)
{
	return saturate(4 * own / max(max(B.skyRadius, B.radius), 1e-5) - 1.5) * smoothstep(1, 2, lerp(B.radius, B.skyRadius, B.share) * maxPx);
}

/// own is the blur radius at the place. What is much less blurred than the farthest thing around does not belong to the background.
/// The surroundings are read in small groups, the depth of the closest ones twice: kept, they would fill the registers and slow down every
/// pixel of the pass, also while playing. The wider ones are read only where they can count, their colours only if there is any sky. Nothing is read where
/// LensIsBackdrop is 0 whatever lies around, and nothing twice where all of it counts in full.
LensBackdrop LensBackdropAt(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, float2 depthSize, float own, LensParams L, LensFrame F)
{
	const int side = 4;
	float2 at = floor((uv + depthOffset) * depthSize);
	float curve = LensCurveBlur(uv, L, F);
	float widest = own;
	float2 sky = 0, seen = 0, blue = 0, plain = 0;
	float least = 1;
	LensBackdrop B;
	B.darkest = 1;
	B.skyLight = 0;
	int i, row;
	float4 rest = 0;
	B.share = B.skyRadius = B.radius = B.hasSky = 0;
	B.skyBlue = 1;
	[branch] if (own <= 0)
		return B;
	[loop] for (row = 0; row < side; row++)
	{
		float4 depths[side];
		float3 display[side];
		[unroll] for (i = 0; i < side; i++)
		{
			float2 offset = 2 * float2(i, row) - side + 1;
			depths[i] = depthTex.Gather(pointClamp, (at + offset) / depthSize) * depthScale;
			display[i] = sceneTex.SampleLevel(linearClamp, uv + offset / depthSize, 0).rgb;
		}
		[unroll] for (i = 0; i < side; i++)
		{
			float4 radii = min((F.blur * (1 - F.focusDistance / max(depths[i], 1e-3)) + curve) / LENS_MAX_COC, 1);
			widest = max(widest, max(LensMax(radii.xyz), radii.w));
			float light = LensMax(LensToScreenLight(LensFromDisplay(display[i])));
			float4 isSky = depths[i] >= LENS_SKY ? 1 : 0;
			sky += float2(dot(isSky, radii), dot(isSky, 1.0));
			plain += float2(dot(1 - isSky, radii), dot(1 - isSky, 1.0));
			least = min(least, min(min(radii.x, radii.y), min(radii.z, radii.w)));
			B.skyLight = max(B.skyLight, light);
			seen += float2(all(isSky > 0) ? 1 : 0, all(isSky > 0) ? smoothstep(0.25, 0.1, light) : 0);
			blue += all(isSky > 0) ? light * float2(LensBlueness(display[i]), 1) : 0;
			B.darkest = min(B.darkest, light);
		}
	}
	[branch] if (sky.y <= 0 && widest * LENS_MAX_COC * F.size.y <= 1)
		return B;
	rest.xy = plain;
	[branch] if (least < 0.625 * widest)
		rest = 0;
	[loop] for (row = 0; row < side && least < 0.625 * widest; row++)
	{
		float4 depths[side];
		[unroll] for (i = 0; i < side; i++)
			depths[i] = depthTex.Gather(pointClamp, (at + 2 * float2(i, row) - side + 1) / depthSize) * depthScale;
		[unroll] for (i = 0; i < side; i++)
		{
			float4 radii = min((F.blur * (1 - F.focusDistance / max(depths[i], 1e-3)) + curve) / LENS_MAX_COC, 1);
			float4 w = depths[i] >= LENS_SKY ? 0 : saturate(4 * radii / max(widest, 1e-5) - 1.5);
			rest.xy += float2(dot(w, radii), dot(w, 1.0));
		}
	}
	B.share = sky.y / max(sky.y + rest.y, 1e-3);
	B.skyRadius = sky.y > 0 ? sky.x / sky.y : LensCoc(1e4, uv, L, F);
	B.radius = rest.y > 0.01 ? rest.x / rest.y : B.skyRadius;
	[branch] if (LensIsBackdrop(own, B, LENS_MAX_COC * F.size.y) <= 0)
		return B;
	const int wide = 32, together = 8;
	const int step_ = F.isMoving ? 4 : 1, first = F.isMoving ? 2 : 0;
	float2 reach = LENS_BACKDROP * float2(F.size.y / F.size.x, 1);
	float hits = sky.y;
	uint isAllSky = 0;
	int start;
	[loop] for (start = 0; start < (F.isMoving ? together : wide); start += together)
	{
		float4 depths[together];
		[unroll] for (i = 0; i < together; i++)
			depths[i] = depthTex.Gather(pointClamp, uv + LensTap(step_ * (start + i) + first, wide) * reach + depthOffset) * depthScale;
		[unroll] for (i = 0; i < together; i++)
		{
			float4 isSky = depths[i] >= LENS_SKY ? 1 : 0;
			hits += dot(isSky, 1.0);
			isAllSky |= all(isSky > 0) ? 1u << (start + i) : 0;
		}
	}
	[branch] if (hits <= 0)
		return B;
	[loop] for (start = 0; start < (F.isMoving ? together : wide); start += together)
	{
		float3 display[together];
		[unroll] for (i = 0; i < together; i++)
			display[i] = sceneTex.SampleLevel(linearClamp, uv + LensTap(step_ * (start + i) + first, wide) * reach, 0).rgb;
		[unroll] for (i = 0; i < together; i++)
		{
			bool isSky = (isAllSky >> (start + i) & 1) != 0;
			float light = LensMax(LensToScreenLight(LensFromDisplay(display[i])));
			B.skyLight = max(B.skyLight, light);
			seen += float2(isSky ? 1 : 0, isSky ? smoothstep(0.25, 0.1, light) : 0);
			blue += isSky ? light * float2(LensBlueness(display[i]), 1) : 0;
		}
	}
	B.skyBlue = max(lerp(1, blue.x / max(blue.y, 1e-3), saturate(blue.y)), 0.05);
	B.hasSky = saturate(hits) * smoothstep(0.9, 0.5, seen.y / (seen.x + 2));
	return B;
}

/// Share of the sky in the given screen light of the picture.
float LensBackdropSky(float light, LensBackdrop B)
{
	float contrast = B.skyLight - B.darkest;
	return lerp(B.share, smoothstep(0.3, 0.7, (light - B.darkest) / max(contrast, 1e-3)), smoothstep(0.1, 0.3, contrast));
}

/// 1 where nothing covers the sky within a blur disc around uv, 0 where a sixth of it is covered. metres is the distance at uv, radius its blur radius.
float LensOpenSky(Texture2D<float4> depthTex, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, float metres, float radius, LensFrame F)
{
	float covered = metres < LENS_SKY ? 1 : 0;
	[loop] for (int i = 0; i < 12 && covered < 2; i++)
	{
		float2 dir;
		sincos(i * LENS_GOLDEN_ANGLE, dir.y, dir.x);
		covered += depthTex.SampleLevel(pointClamp, uv + dir * 1.2 * sqrt((i + 1) / 12.0) * radius * LENS_MAX_COC * float2(F.size.y / F.size.x, 1) + depthOffset, 0).x * depthScale < LENS_SKY ? 1 : 0;
	}
	return saturate(1 - 0.5 * covered);
}

/// How far mixed light is not that of a yellow lamp, 0 to 1.
float LensIsPale(float3 light)
{
	return saturate(5 * light.b / max(LensMax(light), 1e-4) - 1.5);
}

/// Blur radius of a hair or stem that crosses the texel around uv and is only a pixel or two wide, with something much further
/// away on both sides; 0 where there is none. Such a line falls between the texels of the half resolution layer.
float LensThinLine(Texture2D<float4> depthTex, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, float pixelsPerTexel, float farthest, LensParams L, LensFrame F)
{
	float2 texel = 1 / F.size;
	float onePx = 1 / (LENS_MAX_COC * F.size.y);
	float closest = 1;
	float2 place = 0;
	[unroll] for (int i = 0; i < 4; i++)
	{
		float2 at = uv + (float2(i % 2, i / 2) - 0.5) * 0.5 * pixelsPerTexel * texel;
		float c = LensCoc(depthTex.SampleLevel(pointClamp, at + depthOffset, 0).x * depthScale, at, L, F);
		farthest = max(farthest, c);
		if (c < closest)
		{
			closest = c;
			place = at;
		}
	}
	if (closest < 1.5 * onePx)
		return 0;
	[unroll] for (int k = 0; k < 2; k++)
	{
		float2 aside = (k ? float2(0, 1) : float2(1, 0)) * (pixelsPerTexel + 1) * texel;
		float a = LensCoc(depthTex.SampleLevel(pointClamp, place + aside + depthOffset, 0).x * depthScale, place + aside, L, F);
		float b = LensCoc(depthTex.SampleLevel(pointClamp, place - aside + depthOffset, 0).x * depthScale, place - aside, L, F);
		if (min(a, b) > 1.6 * closest + onePx)
			return closest;
	}
	return 0;
}

/// Blur radius of a foreground texel with the share of the texel that the surface covers in the three lowest bits, so that an
/// outline moves by less than a texel. Only for textures with 16 bit floats that are read unfiltered.
float LensPackCovered(float radius, float covered)
{
	uint whole = f32tof16(radius);
	uint packed = (whole & ~7u) | (uint)round(saturate(covered) * 7);
	return f16tof32(packed > whole ? packed - 8 : packed);
}

float LensCovered(float packed)
{
	return (f32tof16(packed) & 7u) / 7.0;
}

/// Places around a texel where the foreground is searched: five rows of five over the given width, then the four middles of the texel.
static const int LENS_PROBES = 29;

/// One of these places in pixels from the middle of the texel.
float2 LensProbeAt(int n, float widest, float pixelsPerTexel)
{
	return n < 25 ? (float2(n % 5, n / 5) - 2) / 5 * widest : (float2((n - 25) % 2, (n - 25) / 2) - 0.5) * 0.5 * pixelsPerTexel;
}

/// Step 1, half resolution or lower. pixelsPerTexel is the downscale ratio. Footprints widen with the blur so that a
/// one pixel light cannot fall between gather taps.
LensLayers LensPrefilter(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp,
	float depthScale, float2 depthOffset, float2 uv, float pixelsPerTexel, LensParams L, LensFrame F)
{
	float2 texel = 1 / F.size;
	float maxPx = LENS_MAX_COC * F.size.y;
	float footprint = 1.7 * maxPx * sqrt(LENS_PI / LensTapLimit(L, F));

	float flame = -LensFlame(sceneTex, depthTex, linearClamp, pointClamp, depthScale, depthOffset, uv, L, F).x;
	float radius = 0;
	float nearFootprint = 1.7 * maxPx * sqrt(LENS_PI / (F.isMoving ? 110 : 520));
	float widest = max(pixelsPerTexel, 2 * nearFootprint);
	const int probes = 5;
	float probe[LENS_PROBES];
	int n;
	[loop] for (int line_ = 0; line_ < probes; line_++)
	{
		float2 offset[probes];
		float depth[probes];
		[unroll] for (n = 0; n < probes; n++)
		{
			offset[n] = (float2(n, line_) - 2) / probes * widest;
			depth[n] = depthTex.SampleLevel(pointClamp, uv + offset[n] * texel + depthOffset, 0).x * depthScale;
		}
		[unroll] for (n = 0; n < probes; n++)
			probe[line_ * probes + n] = -LensCoc(depth[n], uv + offset[n] * texel, L, F);
	}
	[unroll] for (n = 0; n < 4; n++)
	{
		float2 offset = (float2(n % 2, n / 2) - 0.5) * 0.5 * pixelsPerTexel;
		probe[probes * probes + n] = -LensCocPair(depthTex, pointClamp, depthScale, depthOffset, uv + offset * texel, 1, L, F).x;
	}
	[loop] for (n = 0; n < LENS_PROBES; n++)
	{
		float2 offset = LensProbeAt(n, widest, pixelsPerTexel);
		[branch] if (flame > 0 && flame > probe[n])
			if (LensIsInFlame(sceneTex, linearClamp, uv + offset * texel))
				probe[n] = flame;
		float halfWidth = 0.5 * max(pixelsPerTexel, 2 * probe[n] * nearFootprint);
		if (probe[n] * maxPx > (F.isMoving ? 0.5 : LENS_LAYER_FROM) && max(abs(offset.x), abs(offset.y)) <= halfWidth)
			radius = max(radius, probe[n]);
	}

	float2 centre = max(LensCocPair(depthTex, pointClamp, depthScale, depthOffset, uv + 0.25 * texel, 1, L, F), 0);
	float metres = depthTex.SampleLevel(pointClamp, uv + depthOffset, 0).x * depthScale;
	float2 depthSize;
	depthTex.GetDimensions(depthSize.x, depthSize.y);
	LensBackdrop backdrop = LensBackdropAt(sceneTex, depthTex, linearClamp, pointClamp, depthScale, depthOffset, uv, depthSize, centre.x, L, F);
	float isBackdrop = LensIsBackdrop(centre.x, backdrop, maxPx);
	float hasSky = backdrop.hasSky * isBackdrop;
	centre.x = lerp(centre.x, lerp(backdrop.radius, backdrop.skyRadius, backdrop.hasSky), isBackdrop);
	float farBlur = centre.x;
	float widestBlur = max(radius, farBlur);
	float thinLine = F.isMoving || flame > 0 ? 0 : LensThinLine(depthTex, pointClamp, depthScale, depthOffset, uv, pixelsPerTexel, centre.x, L, F);
	if (thinLine > 0)
		centre = thinLine;
	float farWidth = max(pixelsPerTexel, centre.x * footprint);
	float brightest = radius > 0 ? 1 : 0;
	int across = pixelsPerTexel == 2 && farWidth <= 2 ? 2 : 4;
	[loop] for (n = 0; n < across && brightest < LENS_BOOST_FROM; n++)
		[unroll] for (int b = 0; b < 4; b++)
			brightest = max(brightest, LensMax(sceneTex.SampleLevel(pointClamp, uv + (float2(min(b, across - 1), n) - 0.5 * (across - 1)) / across * farWidth * texel, 0).rgb));
	float isOpen = 0;
	[branch] if (brightest >= LENS_BOOST_FROM)
		isOpen = LensOpenSky(depthTex, pointClamp, depthScale, depthOffset, uv, metres, farBlur, F);
	LensBoost boost = LensBoostAt(sceneTex, linearClamp, uv, widestBlur, metres, brightest, isOpen, L, F);

	LensLayers O;
	O.radius = radius;
	O.nearLayer = 0;
	if (radius > 0)
	{
		float width = max(pixelsPerTexel, 2 * radius * nearFootprint);
		float beside = lerp(0.02, 1e-4, smoothstep(5, 10, radius * maxPx));
		float3 sum = 0;
		float weight = 0;
		int side = clamp((int)ceil(width * 0.75), 3, F.isMoving ? 4 : 9);
		[loop] for (int i = 0; i < side * side; i++)
		{
			float2 offset = (float2(i % side, i / side) - 0.5 * (side - 1)) / side * width;
			float2 tapUv = uv + offset * texel;
			float2 tent = 1.05 - 2 * abs(offset) / width;
			float c = -LensCoc(depthTex.SampleLevel(pointClamp, tapUv + depthOffset, 0).x * depthScale, tapUv, L, F);
			[branch] if (flame > 0 && flame > c)
				if (LensIsInFlame(sceneTex, linearClamp, tapUv))
					c = flame;
			float w = tent.x * tent.y * (c > 0.3 * radius ? 1 : beside);
			weight += w;
			sum += w * LensLight(sceneTex, linearClamp, tapUv, boost);
		}
		[branch] if (weight < 0.05 && beside < 0.01)
			[loop] for (int e = 0; e < 16; e++)
			{
				float2 tapUv = uv + (float2(e % 4, e / 4) / 3 - 0.5) * (pixelsPerTexel + 1) * texel;
				float c = -LensCoc(depthTex.SampleLevel(pointClamp, tapUv + depthOffset, 0).x * depthScale, tapUv, L, F);
				[branch] if (flame > 0 && flame > c)
					if (LensIsInFlame(sceneTex, linearClamp, tapUv))
						c = flame;
				float w = c > 0.3 * radius ? 1 : 0;
				weight += w;
				sum += w * LensLight(sceneTex, linearClamp, tapUv, boost);
			}
		float hit = 0, tried = 0;
		[loop] for (int j = 0; j < LENS_PROBES; j++)
		{
			float2 offset = LensProbeAt(j, widest, pixelsPerTexel);
			float isWithin = max(abs(offset.x), abs(offset.y)) <= 0.5 * width ? 1 : 0;
			tried += isWithin;
			hit += probe[j] > 0.5 * radius ? isWithin : 0;
		}
		float packed = LensPackCovered(radius, hit / max(tried, 1));
		O.nearLayer = float4(sum / weight, 1) * packed;
	}

	O.farLayer = 0;
	if (flame > 0)
		return O;

	float2 held = LensSharpFlame(sceneTex, depthTex, linearClamp, pointClamp, depthScale, depthOffset, uv, L, F);
	[branch] if (held.x > 0)
	{
		float3 own = sceneTex.SampleLevel(linearClamp, uv, 0).rgb;
		if (LensHeld(held, own) > 0.5)
		{
			O.farLayer = float4(LensFromDisplay(own), 1) * LENS_IN_FOCUS;
			return O;
		}
	}
	float3 farColor = 0, farScreen = 0, sharpColor = 0;
	float topLight = 0, farWeight = 0, sharpWeight = 0, covered = 0;
	float2 farRadius = 0;
	float each = 16.0 / (across * across);
	[loop] for (int start = 0; start < across * across; start += 4)
	{
		float2 pair[4];
		float3 display[4];
		int k;
		[unroll] for (k = 0; k < 4; k++)
		{
			float2 tapUv = uv + (float2((start + k) % across, (start + k) / across) - 0.5 * (across - 1)) / across * farWidth * texel;
			pair[k] = LensCocAround(depthTex, pointClamp, depthScale, depthOffset, tapUv, depthSize, L, F);
			display[k] = sceneTex.SampleLevel(pointClamp, tapUv, 0).rgb;
		}
		[unroll] for (k = 0; k < 4; k++)
		{
			float2 c = pair[k];
			if (c.x * maxPx < -LENS_BARELY_NEAR * F.size.y)
				continue;
			float2 offset = (float2((start + k) % across, (start + k) / across) - 0.5 * (across - 1)) / across * farWidth;
			float3 color = LensBoosted(display[k], LensBoostFor(hasSky * LensIsSkyColour(display[k], backdrop.skyBlue), boost));
			float edge = max(abs(offset.x), abs(offset.y));
			float box = saturate(0.5 * max(pixelsPerTexel, c.x * footprint) - edge + 1);
			bool isSameSurface = c.x * maxPx > 0.5 * centre.x * maxPx - 2 && c.x * maxPx < 2 * centre.x * maxPx + 3;
			float w = thinLine > 0 ? (edge <= 0.5 * pixelsPerTexel ? 1 : 0) : isSameSurface ? box * saturate(c.y * maxPx) * lerp(1, smoothstep(0.1, 0.4, c.y / max(c.x, 1e-5)), smoothstep(1.5, 4, c.x * maxPx)) : 0;
			w *= each * (1 - LensHeld(held, display[k]));
			farColor += color * w;
			farScreen += LensToScreenLight(color) * w;
			topLight += LensMax(color) * w;
			farRadius += (thinLine > 0 ? thinLine : max(c.x, 0)) * float2(LensMax(color), 1) * w;
			farWeight += w;
			if (c.x * maxPx > 1)
				covered = max(covered, c.x * box);
			float s = edge < pixelsPerTexel ? each : 0;
			sharpColor += color * s;
			sharpWeight += s;
		}
	}
	bool isJustInFront = radius > 0 && radius * LENS_MAX_COC <= 1.05 * LENS_BARELY_NEAR;
	float isShort = smoothstep(2, 0.5, farWeight);
	bool isFilled = false;
	if (isShort > 0 && covered > 0)
	{
		if (brightest < LENS_BOOST_FROM)
			boost = LensBoostAt(sceneTex, linearClamp, uv, widestBlur, metres, 1, LensOpenSky(depthTex, pointClamp, depthScale, depthOffset, uv, metres, farBlur, F), L, F);
		[loop] for (int m = 0; m < 24; m++)
		{
			float2 dir;
			sincos(m * LENS_GOLDEN_ANGLE, dir.y, dir.x);
			float2 tapUv = uv + dir * (2 + 0.35 * m) * texel;
			float2 c = LensCocPair(depthTex, pointClamp, depthScale, depthOffset, tapUv, 1, L, F);
			float w = c.y > 0.5 * covered ? isShort / (1.0 + m) : 0;
			[branch] if (held.x > 0)
				w *= 1 - LensHeld(held, sceneTex.SampleLevel(linearClamp, tapUv, 0).rgb);
			float3 shown = sceneTex.SampleLevel(linearClamp, tapUv, 0).rgb;
			float3 color = LensBoosted(shown, LensBoostFor(hasSky * LensIsSkyColour(shown, backdrop.skyBlue), boost));
			farColor += color * w;
			farScreen += LensToScreenLight(color) * w;
			topLight += LensMax(color) * w;
			farRadius += c.x * float2(LensMax(color), 1) * w;
			farWeight += w;
		}
		isFilled = farWeight > 0.02;
	}
	if (farWeight > 0.5 || isFilled)
	{
		float3 light = farColor / farWeight, screen = farScreen / farWeight;
		float isSkyColour = LensIsSkyColour(sqrt(screen), backdrop.skyBlue);
		float byColour = lerp(backdrop.radius, backdrop.skyRadius, LensBackdropSky(LensMax(screen), backdrop) * isSkyColour);
		float byDepth = lerp(farRadius.x / max(topLight, 1e-5), farRadius.y / farWeight, 0.02 * farWeight / (0.02 * farWeight + topLight));
		float mean = lerp(byDepth, byColour, thinLine > 0 ? 0 : hasSky);
		O.farLayer = float4(lerp(light, LensFromScreenLight(screen), hasSky * LensIsPale(light) * isSkyColour), 1) * max(mean, 4 * LENS_IN_FOCUS);
	}
	else
		O.farLayer = sharpWeight > 0 ? float4(sharpColor / sharpWeight, 1) * (isJustInFront ? LENS_JUST_IN_FRONT : LENS_IN_FOCUS) : 0;
	return O;
}

/// More than the radii in the tile textures are rounded by: the mark leaves them steps of 1 / 32.
static const float LENS_TILE_STEP = 0.04;

/// Largest foreground (x) and background (y) radius that can reach this pixel, from the smallest tile texture. Every tile also knows its
/// neighbours, so a fine tile texture can be read with gaps.
float2 LensTileReach(Texture2D<float4> tileTex, float2 uv, float aspect)
{
	float2 tiles;
	tileTex.GetDimensions(tiles.x, tiles.y);
	int2 last = (int2)tiles - 1;
	int2 at = clamp((int2)(uv * tiles), 0, last);
	float2 needed = 1.6 * LENS_MAX_COC * float2(1 / aspect, 1) * tiles;
	int stride = clamp((int)ceil(max(needed.x, needed.y) / 6), 1, 4);
	int2 range = min((int2)ceil(needed / stride), 6);
	float2 result = 0;
	[loop] for (int y = -range.y; y <= range.y; y++)
		[loop] for (int x = -range.x; x <= range.x; x++)
		{
			int2 tile = clamp(at + int2(x, y) * stride, 0, last);
			float2 radius = saturate(tileTex.Load(int3(tile, 0)).xy - float2(0, LENS_TILE_MARK));
			float2 gap = max(abs((tile + 0.5) / tiles - uv) - 1.5 / tiles, 0) * float2(aspect, 1);
			result = max(result, length(gap) <= radius * LENS_MAX_COC * float2(1.6, 1.1) ? radius : 0);
		}
	return result;
}

/// Distance from the pupil centre to the iris outline along the direction of u. The heart is two circles around
/// (0.5, 0.32) with radius 0.51 and their tangents down to the tip at (0, -1).
float LensOutline(float2 u, LensParams L)
{
	float angle = any(u != 0) ? atan2(u.y, u.x) : 0;
	if (L.shape < 0.5)
	{
		float sector = 2 * LENS_PI / L.blades;
		float a = angle - LENS_PI * 0.5 + L.rotation * sector;
		a -= sector * floor(a / sector + 0.5);
		float polygon = cos(sector * 0.5) / cos(sector * 0.5 - abs(a));
		float straight = 1 - L.curvature;
		return lerp(1, polygon, straight * sqrt(straight));
	}
	if (L.shape < 2.5)
	{
		float points = L.shape < 1.5 ? 5 : 4;
		float inner = L.shape < 1.5 ? 0.42 : 0.3;
		float sector = 2 * LENS_PI / points;
		float a = angle + LENS_PI * 0.5 + L.rotation * sector;
		a = abs(a - sector * floor(a / sector + 0.5));
		float2 tip = float2(1, 0);
		float2 notch = inner * float2(cos(sector * 0.5), sin(sector * 0.5));
		float2 side = notch - tip;
		return (tip.x * side.y - tip.y * side.x) / (cos(a) * side.y - sin(a) * side.x);
	}
	float2 d = float2(abs(cos(angle)), -sin(angle));
	float tangent = 0.898 / max(d.x - 0.898 * d.y, 1e-3);
	if (d.x > 0.898 * d.y && tangent * d.y < -0.021)
		return tangent;
	float along = dot(d, float2(0.5, 0.32));
	return along + sqrt(max(along * along - 0.0923, 0));
}

/// Half width and half length of a disc that the strongest swirl has drawn out along the circle around the centre, in blur radii.
static const float2 LENS_TWISTED = float2(0.38, 1.6);
/// How much the area of a disc grows at least on the way there.
static const float LENS_TWIST_GROWS = 0.25;
/// How fast the swirl beyond the lens itself builds up away from the centre.
static const float LENS_TWIST_RISE = 3;
/// Character of the discs in front of the focus plane, the opposite of the one behind it: cream there is a bubble here. The
/// neutral setting stays slightly creamy.
float LensFrontEdge(float edge)
{
	return edge > 0 ? -0.45 - 0.55 * edge : -0.45 - 1.05 * edge;
}

/// The pupil as seen from one place of the image. Towards the edge the barrel cuts it from both sides and the glass
/// draws it out along the circle around the centre: together the swirl.
struct LensPupilShape
{
	/// Where the pupil directions x and y point on the image, in blur radii.
	float2 radial;
	float2 tangent;
	/// Direction of x on the iris itself.
	float2 axis;
	/// Radius of a round disc with the same area, relative to the blur radius.
	float size;
	/// Length of tangent over the length of radial. The taps lie evenly on the image, not on the iris.
	float drawnOut;
	/// How far the cutting circle has moved in, in pupil radii.
	float cut;
	float clipRadius;
	float stretch;
	/// Front aperture in iris radii: centre, half size. Half size 0 selects the swirl model.
	float4 front;
	/// One over the half size of the front aperture.
	float2 perFront;
	/// Taps in a row where they lie in slanted rows, one over it, and the distance of the rows.
	float3 columns;
	/// Rectangle around the visible pupil in the radial and tangential direction: centre and half size.
	float2 middle;
	/// Evenly scattered taps, for filtered reads only.
	bool isEven;
	/// Most of the iris is visible: taps on a spiral over all of it, which leaves no pattern.
	bool isWhole;
	/// Bubble rim of the background discs: light, width. fill is the light inside: at the centre, rise towards the rim.
	float2 rim;
	float2 fill;
	float2 extent;
	/// Difference between the blur along and across the circle around the centre, as a fraction of LENS_MAX_COC.
	float astigmatism;
	/// Blur across that circle over the blur along it, for the disc that LensPupil is asked about.
	float squash;
	/// How much of the bright rim an astigmatic lens gathers on the side of its discs that faces the centre of the picture.
	float gathered;
};

/// How far the swirl beyond the lens itself has drawn out a disc at the given distance from the centre, 0 to 1.
float LensTwistAt(float far, LensParams L)
{
	return L.twist * (1 - exp(-LENS_TWIST_RISE * pow(max(far, 1e-4), 1.3))) * (L.shape > 0.5 || L.curvature < 0.5 ? 0.5 : 1);
}

/// Draws a disc out along the circle around the centre, whatever shape the lens itself gives it.
LensPupilShape LensDrawnOut(LensPupilShape S, float twist)
{
	[branch] if (twist > 0)
	{
		float2 drawn = lerp(1, LENS_TWISTED / S.extent, twist);
		drawn *= sqrt(max((1 + LENS_TWIST_GROWS * twist) / (drawn.x * drawn.y), 1));
		S.radial *= drawn.x;
		S.tangent *= drawn.y;
		S.drawnOut = drawn.y / drawn.x;
		S.size *= sqrt(drawn.x * drawn.y);
	}
	return S;
}

LensPupilShape LensPupilAt(float2 field, LensParams L, LensFrame F)
{
	LensPupilShape S = (LensPupilShape)0;
	S.squash = 1;
	float edge = max(max(L.edge, LensFrontEdge(L.edge)), 0);
	float isBubble = smoothstep(0.5, 0.6, edge);
	float inside = edge * smoothstep(0, 0.5, edge);
	S.rim = float2((5.9 * edge - 2.9 * edge * edge) * smoothstep(0.1, 0.5, edge), lerp(0.07, 0.052, isBubble));
	S.fill = float2(lerp(1, 0.25 - 0.16 * isBubble * smoothstep(1, 0.6, edge), inside), 0.1 * inside);
	S.size = L.taller;
	S.drawnOut = 1;
	bool isAnamorphic = L.frontStop.x > 0 || L.clipShape > 0;
	float relaxed = isAnamorphic ? lerp(0.35, 1, saturate(2 * (L.squeeze - 1))) : 1;
	float far = length(field);
	float twist = LensTwistAt(far, L);
	if (L.frontStop.x > 0)
	{
		float most = relaxed * (L.shape > 0.5 || L.curvature < 0.5 ? 0.3 : 1);
		float amount = L.swirl * most;
		S.axis = float2(1, 0);
		S.stretch = 1;
		S.clipRadius = 1;
		float2 place = sign(field) * sqrt(LensSquares(field)) * 0.5 / LENS_HALF_HEIGHT;
		float2 halfSize = (L.frontStop.x + 0.3 * saturate(1 - most) + 0.05 * saturate(1 - L.swirl)) * float2(L.frontStop.y * L.squeeze, 1) / L.opening;
		float2 centre = -amount * L.frontStop.zw * place * float2(L.squeeze, 1) / L.opening;
		centre *= min(1, 0.72 / max(length(centre / (1 + halfSize)), 1e-3));
		S.front = float4(centre, halfSize);
		S.perFront = 1 / halfSize;
		S.radial = float2(S.size, 0);
		S.tangent = float2(0, S.size);
		[branch] if (twist > 0)
		{
			float2 away = far > 1e-4 ? field / far : float2(1, 0);
			float3 outwards = float3(away.x * away.x, away.x * away.y, away.y * away.y);
			float3 drawn = lerp(float3(1 / L.squeeze, 0, 1), LENS_TWISTED.x * outwards + LENS_TWISTED.y * float3(outwards.z, -outwards.y, outwards.x), twist);
			S.radial = S.size * float2(drawn.x * L.squeeze, drawn.y);
			S.tangent = S.size * float2(drawn.y * L.squeeze, drawn.z);
			S.drawnOut = length(S.tangent) / length(S.radial);
			S.size *= sqrt((drawn.x * drawn.z - drawn.y * drawn.y) * L.squeeze);
		}
		float2 low = max(-1, centre - halfSize), high = min(1, centre + halfSize);
		S.middle = 0.5 * (low + high);
		S.extent = max(0.5 * (high - low), 0.12);
		S.isWhole = !F.isMoving && S.extent.x * S.extent.y > 0.5;
		if (S.isWhole)
		{
			S.middle = 0;
			S.extent = 1;
		}
		return S;
	}
	float r = sqrt(LensSpread(field));
	S.axis = r > 1e-4 ? normalize(field) : float2(1, 0);
	float amount = L.swirl * r * sqrt(sqrt(r));
	S.cut = amount < 1 ? 1.25 * amount : min(1.25 + 0.38 * (amount - 1), 1.65);
	if (L.shape > 0.5 || L.curvature < 0.5)
		S.cut = max(0.3 * S.cut, 0.14 * r * sqrt(r) * saturate(20 * L.swirl));
	S.cut *= relaxed;
	S.clipRadius = 1 + 2 * L.clipShape;
	S.stretch = 1 + 0.5 * min(amount, 1);
	S.middle = float2(0.5 * S.cut, 0);
	S.extent = float2(1 - 0.5 * S.cut, (L.clipShape > 0.02 ? 1 : sqrt(1 - 0.25 * S.cut * S.cut)) * S.stretch);
	S.radial = S.size * S.axis;
	S.tangent = float2(-S.radial.y, S.radial.x);
	return LensDrawnOut(S, twist);
}

/// Blur across the circle around the centre over the blur along it, for a disc with the given radius. side as in LensPupil.
float LensSquash(float radius, float side, LensPupilShape S)
{
	if (S.astigmatism <= 0)
		return 1;
	float x = S.astigmatism / max(radius, 1e-4);
	return side > 0 ? min(sqrt((1 - x) * (1 - x) + 0.6 * x * x / (1 + x * x)), 2) : min(1 + x, 1.6);
}

/// The pupil with the rectangle of its taps wide enough for discs with radii between least and widest.
LensPupilShape LensPupilFor(float least, float widest, float side, LensPupilShape S)
{
	if (S.astigmatism <= 0)
		return S;
	float a = LensSquash(widest, side, S), b = LensSquash(least, side, S) * least / widest;
	S.middle.x = 0;
	S.extent.x = (1 - 0.5 * S.cut) * max(a, b);
	S.squash = a;
	return S;
}

/// Logarithm of how much brighter than its sides the rim of a disc is towards the centre of the picture, from the middle of
/// the picture on. Away from the centre it is as much weaker.
static const float LENS_RIM_GATHERED = 1.5;

/// LensPupilAt for photographs. Stopping down pulls the iris inside the barrel, so the cut goes away, and the discs of an
/// astigmatic lens get their stretch from LensSquash. Its barrel cuts them evenly from both sides, so they stay where they are.
/// The swirl beyond the lens itself comes last and takes the place of its own stretch, open or stopped down.
LensPupilShape LensPhotoPupilAt(float2 field, LensParams L, LensFrame F, bool isAstigmatic)
{
	if (!isAstigmatic)
		return LensPupilAt(field, L, F);
	float twist = LensTwistAt(length(field), L);
	L.twist = 0;
	field *= min(1, sqrt(L.imageCircle / max(LensSpread(field), 1e-6)));
	LensPupilShape S = LensPupilAt(field, L, F);
	float r2 = LensSpread(field);
	S.cut = max(2 - (2 - S.cut) / L.opening, 0);
	S.stretch = 1;
	S.extent.y = sqrt(1 - 0.25 * S.cut * S.cut);
	S.gathered = LENS_RIM_GATHERED * L.opening * saturate(3 * sqrt(r2) - 0.6);
	S.astigmatism = max(L.astigmatism * L.swirl * L.opening * saturate(2 * L.opening) * r2 * (1 - twist), 1e-5);
	return LensDrawnOut(S, twist);
}

/// Lens with the squeeze it has at a place of the image. A squeeze of 1 stays 1.
LensParams LensSqueezedAt(float2 uv, LensParams L, LensFrame F)
{
	L.squeeze = 1 + (L.squeeze - 1) * (1 + L.disc.w * LensSquares(LensField(uv, F)).x / LENS_SIDE);
	L.taller = LensTaller(L.squeeze);
	return L;
}

/// Difference of the blur radius between green and blue at full aperture for fringe 1, as a fraction of the
/// image height. The same for every disc size, so it shows most just outside of the focus.
static const float LENS_AXIAL = 0.002;

/// The same as a part of a blur radius given as a fraction of LENS_MAX_COC.
float LensAxial(float radius, LensParams L)
{
	return min(LENS_AXIAL * L.fringe * L.opening / max(radius * LENS_MAX_COC, 1e-5), 0.25);
}

/// How fast the bright rim of an astigmatic lens fades as its discs grow.
static const float LENS_RIM_FADE = 28;

/// Rings of polished glass from the centre of a disc to its rim.
static const float LENS_RINGS = 4.5;

/// Round iris with evenly lit background discs, by far the most frequent case.
bool LensIsPlain(LensParams L)
{
	return abs(L.edge) < 0.01 && L.shape < 0.5 && L.curvature >= 0.99;
}

/// Distance from the pupil centre, or that from the edge of the front aperture where it cuts deeper.
float LensPupilRadius(float2 p, float r, LensPupilShape S, bool hasFront)
{
	if (!hasFront)
		return r;
	float2 q = p - S.front.xy;
	float2 inFront = q * S.perFront;
	return max(r, 1 + length(q) * (1 - rsqrt(max(dot(inFront, inFront), 1e-6))));
}

/// Share of the light that the swirl leaves.
float LensPupilClip(float2 p, float soft, LensPupilShape S)
{
	if (S.cut <= 0.01)
		return 1;
	float2 q = float2(p.x - (S.clipRadius - 1 + S.cut), p.y);
	return saturate((S.clipRadius - length(q)) / soft + 0.5);
}

/// Light transmitted at a position of the pupil given in the radial and tangential direction, iris radius 1.
/// side is +1 behind the focus plane and -1 in front of it. axial is the colour difference from LensAxial.
/// isPlain leaves out all that LensIsPlain rules out.
float3 LensPupil(float2 p, float side, float soft, float axial, LensPupilShape S, LensParams L, bool hasFront, bool isPlain)
{
	p.y /= S.stretch;
	bool isAstigmatic = S.astigmatism > 0;
	if (isAstigmatic)
	{
		p.x = p.x / S.squash + 0.5 * S.cut;
		soft /= sqrt(min(S.squash, 1));
	}
	float r = length(p);
	float t = r;
	[branch] if (!isPlain && (L.shape > 0.5 || L.curvature < 0.99))
	{
		float2 q = S.axis * p.x + float2(-S.axis.y, S.axis.x) * p.y;
		if (L.shape > 2.5)
			q.y += -0.085;
		t = length(q) / max(LensOutline(q, L), 1e-3);
	}
	float radius = LensPupilRadius(p, t, S, hasFront);
	if (isAstigmatic && S.cut > 0)
		radius = max(radius, 1 - S.clipRadius + length(float2(p.x - (S.clipRadius - 1 + S.cut), p.y)));
	float3 tc = radius - side * axial * (isAstigmatic ? float3(0.2, 0.3, -0.3) : float3(-0.15, 0.6, -0.6));
	float3 inside = saturate((1 - tc) / soft + 0.5);
	[branch] if (all(inside <= 0))
		return 0;

	float edge = side > 0 ? L.edge : LensFrontEdge(L.edge);
	edge *= edge < 0 && (L.shape > 0.5 || L.curvature < 0.5) ? 0.35 : 1;
	float3 profile = 1;
	[branch] if (!isPlain && edge < 0)
	{
		float3 fall = saturate(1 - tc * tc);
		profile = lerp(1, 2.3 * fall * sqrt(sqrt(fall)), -edge);
	}
	else [branch] if (!isPlain && edge > 0)
	{
		float width = max(S.rim.y, soft * 0.6);
		float bright = S.rim.x;
		if (isAstigmatic)
		{
			float near = min(LENS_RIM_FADE * axial, 1.3);
			bright *= near * near * exp(S.gathered * clamp((0.5 * S.cut - p.x) / (1 - 0.5 * S.cut), -1, 1));
		}
		profile = S.fill.x + S.fill.y * tc * tc + bright * (S.rim.y / width) * exp(-abs((isAstigmatic ? tc.g : tc) - 0.985) / width);
	}
	float hairline = max(0.04, 0.6 * soft);
	profile *= 1 + L.disc.x * (0.04 / hairline) * exp(-abs(tc - 0.95) / hairline);
	float2 lean = hasFront ? S.front.xy : float2(S.cut, 0);
	[branch] if (L.disc.y != 0)
		profile *= 1 + L.disc.y * cos(LENS_RINGS * 2 * LENS_PI * length(p - 0.25 * lean)) * saturate(1.5 - 3 * LENS_RINGS * soft) + clamp(L.disc.z * dot(p, lean), -0.6, 0.6);
	else
		profile *= 1 + clamp(L.disc.z * dot(p, lean), -0.6, 0.6);
	float3 light = inside * profile;
	return isAstigmatic ? light / S.squash : light * LensPupilClip(p, soft, S);
}

/// Taps for a pupil with the given half size: one per layer texel until the limit is reached.
int LensPupilTaps(float radius, float2 extent, int limit, LensPupilShape S)
{
	radius *= S.size;
	limit = (int)(limit * max(S.size * S.size, 1));
	if (S.front.z > 0)
		return LensTaps(radius * sqrt(extent.x * extent.y * 1.2), limit * 1.2, true);
	return LensTaps(radius * sqrt(extent.x * extent.y), limit, false);
}

float3 LensPupilColumns(int taps, float2 extent, LensPupilShape S)
{
	float columns = max(round(sqrt(taps * extent.x / (extent.y * S.drawnOut))), 1);
	return float3(columns, 1 / columns, columns / taps);
}

/// Evenly spaced taps over the visible pupil: a spiral for a round one, slanted rows for a narrow one.
float2 LensPupilTap(int i, int taps, LensPupilShape S, float2 extent, bool hasFront)
{
	float2 p;
	if (hasFront && S.isEven && !S.isWhole)
		p = frac(float2(0.7548777, 0.5698403) * i + 0.5) * 2 - 1;
	else if ((!hasFront && extent.y * S.drawnOut < 1.3 * extent.x) || (hasFront && S.isWhole))
	{
		float a = i * LENS_GOLDEN_ANGLE;
		sincos(a, p.y, p.x);
		p *= sqrt((i + 0.1) / taps);
	}
	else
	{
		float row = floor((i + 0.5) * S.columns.y);
		p = float2((i - row * S.columns.x + frac(row * 0.61803399)) * S.columns.y, (row + 0.5) * S.columns.z) * 2 - 1;
	}
	p *= extent;
	return p + S.middle;
}

/// What LensWithSky needs of every premultiplied tap: its light as the screen shows it, and how much of its light comes from the sky.
float2 LensSkyIn(float4 s, float3 radii)
{
	float top = LensMax(s.rgb);
	return float2(top / (s.a + top), top / max(s.a, 1e-5) * saturate((s.a - radii.x) / max(radii.y - radii.x, 1e-5)));
}

/// How much of a tap with this blur radius is not sky.
float LensIsFront(float radius, float3 radii)
{
	return saturate((radii.y - radius) / max(radii.y - radii.x, 1e-5));
}

/// 1 where a solid thing ends before the sky, 0 in a crown: there either the thing or the sky lies on one side only, around a place in a
/// crown both lie on all sides. front is the sum of the places in the kernel, of the blur radii and of the weights of what is not
/// sky, all the sum of the places and of the weights of all taps, reach the blur radius of the kernel.
float LensIsOneSided(float4 front, float3 all, float reach)
{
	float3 sky = all - front.xyw;
	front.xy *= reach / max(front.z, 1e-6);
	sky.xy /= max(sky.z, 1e-5);
	return smoothstep(0.15, 0.35, sqrt(max(dot(front.xy, front.xy), dot(sky.xy, sky.xy))));
}

/// How far something with this blur radius is too close to be a crown in front of the sky: its leaves are about as blurred as the sky.
float LensIsClose(float radius, float3 radii)
{
	return smoothstep(0.85, 0.5, radius / radii.y);
}

/// Mixes the sky with what covers a part of it as the screen does. Mixed as light, it would eat holes into leaves. color is the
/// mixed light, sky the mean of LensSkyIn, top the mean of the brightest channel with the same weights, radius the mean blur radius, solid how far
/// something solid ends here, which the sky outshines as in light. Lamps stay as they are: they are closer, or yellow, or
/// brighter than any sky, or nothing covers the sky around them.
float3 LensWithSky(float3 color, float2 sky, float top, float radius, float solid, float3 radii)
{
	top = max(top, 1e-4);
	float shown = min(sky.x, 0.95);
	float isSky = saturate(1.5 * sky.y / top);
	isSky *= (1 - solid) * LensIsPale(color) * saturate(3.2 - 0.2 * top / max(shown, 1e-4)) * LensSkyCovered(radius, radii);
	return color * lerp(1, min(shown / (1 - shown) / top, 1), isSky);
}

/// Whether the far layer shows something clearly further away than a foreground texel with the blur radius own. A surface
/// just in front of the focus plane counts for what is much closer than itself, never for its own neighbours.
bool LensIsBehind(Texture2D<float4> farTex, Texture2D<float4> nearTex, bool hasNear, SamplerState pointClamp, float2 uv, float layerHeight, float own)
{
	float a = farTex.SampleLevel(pointClamp, uv, 0).a;
	if (a >= 0.75 * LENS_IN_FOCUS)
		return true;
	return hasNear && a >= 0.5 * LENS_JUST_IN_FRONT && nearTex.SampleLevel(pointClamp, LensNearUv(uv, layerHeight), 0).a < 0.4 * own;
}

/// Background hidden by a foreground texel, filled in from what is visible around it: the closest places in all directions
/// count most, so the middle of a rope does not flip from one side to the other. Premultiplied like the far layer, 0 where
/// nothing visible is near.
float4 LensFillHidden(Texture2D<float4> farTex, Texture2D<float4> nearTex, bool hasNear, SamplerState pointClamp, float2 uv, float2 toUv, float layerHeight)
{
	float own = hasNear ? nearTex.SampleLevel(pointClamp, LensNearUv(uv, layerHeight), 0).a : 0;
	const int directions = 24;
	float4 sum = 0;
	float total = 0;
	[loop] for (int i = 0; i < directions; i++)
	{
		float2 dir;
		sincos((i + 0.5) * 2 * LENS_PI / directions, dir.y, dir.x);
		float d = 0.012, before = 0;
		[loop] for (int k = 0; k < 16; k++)
		{
			if (LensIsBehind(farTex, nearTex, hasNear, pointClamp, uv + dir * d * toUv, layerHeight, own))
				break;
			before = d;
			d = d * 1.22 + 0.008;
		}
		if (k == 16)
			continue;
		float middle = 0.5 * (before + d);
		if (LensIsBehind(farTex, nearTex, hasNear, pointClamp, uv + dir * middle * toUv, layerHeight, own))
			d = middle;
		float radius = farTex.SampleLevel(pointClamp, uv + dir * d * toUv, 0).a;
		[loop] for (int n = 0; n < 4; n++)
		{
			float2 at = uv + dir * (d + n * max(0.3 * radius, 0.012)) * toUv;
			if (n > 0 && !LensIsBehind(farTex, nearTex, hasNear, pointClamp, at, layerHeight, own))
				continue;
			float4 s = farTex.SampleLevel(pointClamp, at, 0);
			float w = 1 / (d * d * d);
			sum += float4(LensToScreenLight(s.rgb / s.a), s.a) * w;
			total += w;
		}
	}
	if (total <= 0)
		return 0;
	sum /= total;
	return float4(LensFromScreenLight(sum.rgb), 1) * sum.a;
}

/// Soft edge of a surface that covers the given share of the lens. A bright surface spreads as light; a dark one keeps its
/// outline against a bright background as on the screen.
float3 LensOver(float3 behind, float3 front, float3 share)
{
	if (LensMax(front) > LensMax(behind))
		return lerp(behind, front, share);
	return LensFromScreenLight(lerp(LensToScreenLight(behind), LensToScreenLight(front), share));
}

/// Blur radii between which a neighbour of a surface with the radius own belongs to the same picture. What is less blurred lies in
/// front of it, what is more blurred lies behind it. Surfaces in focus have no blurred edge. From two
/// and a half pixels on, the half resolution layer draws the edge itself and needs a background that is blurred much more.
float2 LensEdgeLimits(float own, LensFrame F)
{
	float onePx = 1 / (LENS_MAX_COC * F.size.y);
	if (F.isMoving)
		return float2(0, 2);
	return float2(max(min((own - onePx) / 2, 2.5 * onePx), own / 5), own < 1.5 * onePx ? 40 * onePx : own < 2.5 * onePx ? 2 * own + onePx : 5 * own);
}

/// Share of the light that a surface spreads over the background beside it in the half resolution layer. Below two and a
/// half pixels of blur LensRimAt takes over at full resolution.
float LensDrawnByLayer(float radius, LensFrame F)
{
	return F.isMoving ? 1 : smoothstep(1.8, 2.6, radius * LENS_MAX_COC * F.size.y);
}

/// How open the background with the given blur radius is around a place, 0 to 1. Small gaps, such as sky between leaves, have no
/// outline to keep: they become discs. Behind hair, ropes and leaves a weakly blurred background
/// decides unsteadily from pixel to pixel, so it counts as closed.
float LensOpenness(Texture2D<float4> layerTex, SamplerState pointClamp, float2 uv, float radius, float2 layerSize, LensFrame F)
{
	if (radius * LENS_MAX_COC * F.size.y < 14)
		return 0;
	const int taps = 24;
	float2 toUv = 3.5 * radius * LENS_MAX_COC * float2(layerSize.y / layerSize.x, 1);
	float share = 0;
	[loop] for (int i = 0; i < taps; i++)
		share += layerTex.SampleLevel(pointClamp, uv + LensTap(i, taps) * toUv, 0).a > 0.3 * radius ? 1.0 / taps : 0;
	return smoothstep(0.35, 0.45, share);
}

/// Most taps for the light on either side of a blurred edge, and for how much of the lens the surface covers.
static const int LENS_EDGE_TAPS = 128;
static const int LENS_BEHIND_TAPS = 160;

/// Adds the background to the inner side of a blurred edge: already blurred by its own radius and filled only from texels that
/// belong to it, as it continues behind the surface.
float3 LensWithBehind(float3 color, Texture2D<float4> farTex, SamplerState pointClamp, float2 uv, float2 toUv, float own, float maxTexels, LensPupilShape S, LensParams L, LensFrame F, bool hasFront, bool isPlain)
{
	float from = LensEdgeLimits(own, F).y;
	float axial = LensAxial(own, L);
	S = LensPupilFor(own, own, 1, S);
	int taps = LensPupilTaps(own * maxTexels, S.extent, F.isMoving ? 98 : LENS_BEHIND_TAPS, S);
	float spacing = sqrt(LENS_PI * S.extent.x * S.extent.y / taps);
	float2 extent = S.extent + 0.5 * spacing;
	S.columns = LensPupilColumns(taps, extent, S);
	float3 hidden = 0, total = 0;
	float radius = 0;
	[loop] for (int i = 0; i < taps; i++)
	{
		float2 p = LensPupilTap(i, taps, S, extent, hasFront);
		float a = farTex.SampleLevel(pointClamp, uv - (S.radial * p.x + S.tangent * p.y) * own * (1 + axial) * toUv, 0).a;
		float3 w = LensPupil(p * (1 + axial), 1, max(spacing, 0.75 / (own * maxTexels)), axial, S, L, hasFront, isPlain);
		total += w;
		if (a > from)
		{
			hidden += w;
			radius += a * w.y;
		}
	}
	if (hidden.y < 0.01 * total.y)
		return color;
	radius /= hidden.y;
	S = LensPupilFor(radius, radius, 1, S);
	taps = LensPupilTaps(radius * maxTexels, S.extent, LENS_EDGE_TAPS, S);
	spacing = sqrt(LENS_PI * S.extent.x * S.extent.y / taps);
	extent = S.extent + 0.5 * spacing;
	S.columns = LensPupilColumns(taps, extent, S);
	float3 sum = 0, weight = 0;
	[loop] for (int k = 0; k < taps; k++)
	{
		float2 p = LensPupilTap(k, taps, S, extent, hasFront);
		float4 s = farTex.SampleLevel(pointClamp, uv - (S.radial * p.x + S.tangent * p.y) * radius * toUv, 0);
		if (s.a < 0.5 * radius)
			continue;
		float3 w = LensPupil(p, 1, max(spacing, 0.75 / (radius * maxTexels)), LensAxial(radius, L), S, L, hasFront, isPlain);
		sum += s.rgb / s.a * w;
		weight += w;
	}
	return any(weight < 1e-4) ? color : LensOver(sum / weight, color, 1 - hidden / max(total, 1e-5));
}

/// Adds the outer side of a blurred edge: surfaces with a blur radius up to most that spread over the background beside them.
float3 LensWithCloser(float3 color, Texture2D<float4> farTex, SamplerState pointClamp, float2 uv, float2 toUv, float most, float maxTexels, LensPupilShape S, LensParams L, LensFrame F, bool hasFront, bool isPlain)
{
	S = LensPupilFor(most, most, 1, S);
	float whole = S.squash;
	int taps = LensPupilTaps(most * maxTexels, S.extent, LENS_EDGE_TAPS, S);
	float spacing = sqrt(LENS_PI * S.extent.x * S.extent.y / taps);
	float2 extent = S.extent + 0.5 * spacing;
	S.columns = LensPupilColumns(taps, extent, S);
	float3 sum = 0, weight = 0, total = 0;
	[loop] for (int i = 0; i < taps; i++)
	{
		float2 p = LensPupilTap(i, taps, S, extent, hasFront);
		float4 s = farTex.SampleLevel(pointClamp, uv - (S.radial * p.x + S.tangent * p.y) * most * toUv, 0);
		S.squash = whole;
		total += LensPupil(p, 1, spacing, LensAxial(most, L), S, L, hasFront, isPlain);
		if (s.a >= most || s.a * maxTexels < 0.125)
			continue;
		float scale = most / s.a;
		S.squash = LensSquash(s.a, 1, S);
		float3 w = LensPupil(p * scale, 1, max(spacing, 0.75 / (s.a * maxTexels)), LensAxial(s.a, L), S, L, hasFront, isPlain) * scale * scale * LensDrawnByLayer(s.a, F);
		sum += s.rgb / s.a * w;
		weight += w;
	}
	return any(weight < 1e-4) ? color : LensOver(color, sum / weight, weight / (total + weight));
}

/// Whether a surface just in front of the focus plane lies beside something much closer. It is the background there, so what
/// it hides itself must not shine through the closer outline as a thin line.
bool LensIsUnderCloser(Texture2D<float4> nearTex, SamplerState pointClamp, float2 uv, float2 layerSize)
{
	float own = nearTex.SampleLevel(pointClamp, LensNearUv(uv, layerSize.y), 0).a;
	float closest = 0;
	[unroll] for (int i = 0; i < 16; i++)
	{
		float2 dir;
		sincos(i * LENS_PI / 4, dir.y, dir.x);
		closest = max(closest, nearTex.SampleLevel(pointClamp, LensNearUv(uv + dir * (i < 8 ? 1.5 : 3) / layerSize, layerSize.y), 0).a);
	}
	return own > 0 && closest > 2.5 * own;
}

/// Blocks with a blur radius of at least this many texels and hardly any difference in it share their taps: every pixel takes a part of one kernel in the
/// middle of the block. First a sixteenth each, which is enough where light and blur are even, then a quarter each where the taps lie more than
/// LENS_COARSE texels apart, as the next step smooths over more than a block there.
static const float LENS_SHARED_FROM = 8;
static const float LENS_SHARED_ALIKE = 0.97;
static const float LENS_COARSE = 1.6;

/// The taps of a large kernel come in this many rounds, each spread evenly over all of it. Where the first ones find even light and even
/// blur, the rest would not change the mean by one level of the display. Discs with a bright
/// rim need one round less, each with more taps.
static const int LENS_PARTS = 5;
static const int LENS_PARTS_FROM = 80;
/// Taps around the middle that all belong to the first round: something in focus beside a place counts only there, but much.
static const int LENS_INNER = 16;
/// Differences in the first round, as a display value and as a part of the blur radius, up to which it is enough. Every further round allows as much again.
static const float LENS_EVEN_LIGHT = 0.12;
static const float LENS_EVEN_BLUR = 0.25;
/// Change of the mean from one round to the next, as a display value, from which on the rest is left out.
static const float LENS_SETTLED = 0.004;

/// Step 2, background. Between surfaces of different blur the layer is read unfiltered, or clipped metal in focus would leak
/// into the discs beside it. The kernel is as wide as the widest blur nearby, up to 1.7 times that of the texel itself, so a
/// light behind something slightly closer still gives a whole disc. What only LensWithSky needs is summed only where anything as blurred as the
/// sky can be in reach. Premultiplied; a stays the blur radius for the smoothing step and the composite.
float4 LensGatherFarWith(Texture2D<float4> farTex, Texture2D<float4> nearTex, bool hasNear, SamplerState linearClamp, SamplerState pointClamp, float2 uv, float2 layerSize, float nearby, LensParams L, LensFrame F, bool hasFront, bool isPlain, bool isAstigmatic)
{
	float maxTexels = LENS_MAX_COC * layerSize.y;
	float4 own = farTex.SampleLevel(pointClamp, uv, 0);
	int2 pixel = (int2)(uv * layerSize), lane = pixel & 1;
	float2 side = 1 - 2 * lane;
	float3 most = LensQuadMost(float4(own.a, -own.a, nearby, 0), side).xyz;
	bool isShared = !F.isMoving && -most.y * maxTexels > LENS_SHARED_FROM && -most.y > LENS_SHARED_ALIKE * most.x;
	float3 mean = 0.25 * LensQuadSum(own, side).rgb;
	float2 from = uv;
	if (isShared)
	{
		own = float4(mean, 0.5 * (most.x - most.y));
		nearby = most.z;
		from = ((pixel & ~1) + 1) / layerSize;
	}
	L = LensSqueezedAt(from, L, F);
	float2 toUv = float2(1 / L.squeeze, 1) * maxTexels / layerSize;
	bool isHidden = own.a < 0.75 * LENS_IN_FOCUS;
	[branch] if (isHidden && hasNear && own.a >= 0.5 * LENS_JUST_IN_FRONT)
		if (LensIsUnderCloser(nearTex, pointClamp, uv, layerSize))
			return own;
	[branch] if (isHidden)
		own = LensFillHidden(farTex, nearTex, hasNear, pointClamp, uv, maxTexels / layerSize, layerSize.y);
	float centre = own.a;
	float reachTexels = centre * maxTexels;
	if (reachTexels < 0.375)
		return own;

	LensPupilShape S = LensPhotoPupilAt(LensField(from, F), L, F, isAstigmatic);
	S.isEven = S.front.z > 0;
	float widest = clamp(nearby, centre, 1.7 * centre);
	float reach = widest * (1 + LensAxial(centre, L));
	reachTexels = reach * maxTexels;
	S = LensPupilFor(centre, reach, 1, S);
	int taps = LensPupilTaps(reachTexels, S.extent, LensTapLimit(L, F), S);
	float spacing = sqrt(LENS_PI * S.extent.x * S.extent.y / taps);
	float2 extent = S.extent + 0.5 * spacing;
	S.columns = LensPupilColumns(taps, extent, S);
	float rim = (1 + spacing) * (1 + spacing);
	float2 limits = float2(0, 2);
	[branch] if (!F.isMoving && LensOpenness(farTex, pointClamp, from, nearby, layerSize, F) > 0.5)
		limits = LensEdgeLimits(centre, F);
	float onePx = 1 / (LENS_MAX_COC * F.size.y);
	float unfilteredFrom = limits.y < 2 && centre < 12 * onePx ? min(1.15 * centre, limits.y) : limits.y;
	float sureFrom = centre < 40 * onePx ? 1.5 * onePx : onePx;
	float behindFrom = limits.x > 0 && centre < 1.5 * onePx ? 2 * centre + onePx : limits.y;
	float ownLight = LensMax(own.rgb) / own.a;
	bool hasBehind = false, hasCloser = false;
	int seen = 0;
	float3 skyRadii = LensSkyRadii(from, L, F);
	float longest = max(length(S.radial), length(S.tangent)) * (hasFront ? 1 + spacing : length(abs(S.middle) + extent));
	bool hasSky = nearby + LENS_TILE_STEP >= skyRadii.x || reach * longest > 1.1 * skyRadii.x;
	float3 sum = 0, weight = 0;
	float2 sky = 0;
	float4 front = 0;
	float2 places = 0;
	float topSum = 0, radiusSum = 0;
	float2 lights = float2(1, 0), radii = float2(1, 0);
	bool isCoarse = spacing * reachTexels > LENS_COARSE;
	int mostParts = hasFront || isAstigmatic ? LENS_PARTS : LENS_PARTS - 1;
	int part = 0, parts = 1, stage = !isShared ? 2 : isCoarse ? 1 : 0;
	[branch] if (stage == 2 && taps >= LENS_PARTS_FROM)
		parts = mostParts;
	int inner = parts > 1 ? LENS_INNER : 0, stride = stage == 0 ? 16 : stage == 1 ? 4 : parts;
	from = stage == 2 ? uv : from;
	int offset = (stage == 0 ? 4 : stage == 1 ? 1 : 0) * (lane.x + 2 * lane.y), next = offset;
	float3 last = 10;
	[loop] for (int n = 0; n < 3 * taps; n++)
	{
		[branch] if (next - offset >= taps)
		{
			[branch] if (stage < 2)
			{
				sum = LensQuadSum(float4(sum, 0), side).xyz;
				weight = LensQuadSum(float4(weight, 0), side).xyz;
				float4 more = LensQuadSum(float4(sky, places), side);
				sky = more.xy;
				places = more.zw;
				front = LensQuadSum(front, side);
				more = LensQuadSum(float4(topSum, radiusSum, hasBehind ? 1 : 0, hasCloser ? 1 : 0), side);
				topSum = more.x;
				radiusSum = more.y;
				hasBehind = more.z > 0.5;
				hasCloser = more.w > 0.5;
				more = LensQuadMost(float4(-lights.x, lights.y, -radii.x, radii.y), side);
				if (stage == 1 || (more.x + more.y < LENS_EVEN_LIGHT && more.z + more.w < LENS_EVEN_BLUR * centre && all(weight > 0)))
					break;
				sum = weight = 0;
				sky = places = 0;
				front = 0;
				topSum = radiusSum = 0;
				lights = radii = float2(1, 0);
				stage = 2;
				parts = taps >= LENS_PARTS_FROM ? mostParts : 1;
				inner = parts > 1 ? LENS_INNER : 0;
				stride = parts;
				next = offset = 0;
				from = uv;
			}
			else
			{
				part++;
				mean = sqrt(LensToScreenLight(sum / max(weight, 1e-4)));
				bool isEven = lights.y - lights.x < LENS_EVEN_LIGHT * part && radii.y - radii.x < LENS_EVEN_BLUR * part * centre;
				if (part >= parts || (weight.g > 0 && (isEven || LensMax(abs(mean - last)) < LENS_SETTLED)))
					break;
				last = mean;
				next = inner + part;
			}
		}
		int i = next;
		next += i < inner ? 1 : stride;
		float2 p = LensPupilTap(i, taps, S, extent, hasFront);
		if (i >= taps || (hasFront && dot(p, p) > rim))
			continue;
		float2 tapUv = from - (S.radial * p.x + S.tangent * p.y) * reach * toUv;
		float4 s = farTex.SampleLevel(linearClamp, tapUv, 0);
		[branch] if ((s.a < 0.85 * centre || s.a > unfilteredFrom) && !F.isMoving)
			s = lerp(farTex.SampleLevel(pointClamp, tapUv, 0), s, s.a > unfilteredFrom ? 0 : smoothstep(0.65, 0.85, s.a / centre));
		if (s.a * maxTexels < 0.125)
			continue;
		seen++;
		float shade = sqrt(LensMax(s.rgb) / (s.a + LensMax(s.rgb)));
		lights = float2(min(lights.x, shade), max(lights.y, shade));
		radii = float2(min(radii.x, s.a), max(radii.y, s.a));
		[branch] if (s.a < limits.x || s.a > behindFrom)
		{
			bool isBehind = s.a > limits.y || s.a > behindFrom && LensMax(s.rgb) > 2 * ownLight * s.a;
			bool isCloser = s.a < limits.x && (s.a >= sureFrom || LensMax(s.rgb) < 0.5 * ownLight * s.a);
			hasBehind = hasBehind || s.a > limits.y;
			hasCloser = hasCloser || (isCloser && LensDrawnByLayer(s.a, F) > 0 && length(p) * reach < 1.2 * s.a + 2 / maxTexels);
			if (isBehind || isCloser)
				continue;
		}
		float radius = clamp(s.a, 0.375 / maxTexels, widest);
		float scale = reach / radius;
		float soft = max(spacing, 0.75 / (radius * maxTexels));
		S.squash = LensSquash(radius, 1, S);
		float3 w = LensPupil(p * scale, 1, soft, LensAxial(radius, L), S, L, hasFront, isPlain) * scale * scale;
		if (isAstigmatic)
			w *= max(smoothstep(0.6, 1.4, radius / (spacing * reach)), radius > 0.5 * centre ? 1 : 0);
		sum += s.rgb / s.a * w;
		weight += w;
		[branch] if (hasSky)
		{
			sky += LensSkyIn(s, skyRadii) * w.y;
			front += float4(p, s.a, 1) * LensIsFront(s.a, skyRadii) * w.y;
			places += p * w.y;
			topSum += LensMax(s.rgb) / s.a * w.y;
			radiusSum += s.a * w.y;
		}
	}
	if (any(weight < 1e-4) && !hasBehind && !hasCloser)
		return own;
	float3 color = any(weight < 1e-4) ? own.rgb / own.a : sum / weight;
	[branch] if (hasSky && all(weight >= 1e-4))
		color = LensWithSky(color, sky / weight.y, topSum / weight.y, radiusSum / weight.y, LensIsOneSided(front, float3(places, weight.y), reach) * LensIsClose(front.z / max(front.w, 1e-5), skyRadii), skyRadii);
	[branch] if (hasBehind && LensDrawnByLayer(centre, F) > 0)
		color = LensWithBehind(color, farTex, pointClamp, from, toUv, centre, maxTexels, S, L, F, hasFront, isPlain);
	[branch] if (hasCloser)
		color = LensWithCloser(color, farTex, pointClamp, from, toUv, limits.x, maxTexels, S, L, F, hasFront, isPlain);
	if (isHidden)
		color = LensFromScreenLight(lerp(LensToScreenLight(own.rgb / own.a), LensToScreenLight(color), smoothstep(0, 0.5, (float)seen * parts / (taps * part))));
	return float4(color, 1) * max(centre, 4 * LENS_IN_FOCUS);
}

float4 LensGatherFar(Texture2D<float4> farTex, Texture2D<float4> nearTex, bool hasNear, SamplerState linearClamp, SamplerState pointClamp, float2 uv, float2 layerSize, float nearby, LensParams L, LensFrame F)
{
	bool isPlain = LensIsPlain(L);
	[branch] if (L.frontStop.x > 0)
		return LensGatherFarWith(farTex, nearTex, hasNear, linearClamp, pointClamp, uv, layerSize, nearby, L, F, true, isPlain, false);
	[branch] if (L.astigmatism > 0)
		return LensGatherFarWith(farTex, nearTex, hasNear, linearClamp, pointClamp, uv, layerSize, nearby, L, F, false, isPlain, true);
	return LensGatherFarWith(farTex, nearTex, hasNear, linearClamp, pointClamp, uv, layerSize, nearby, L, F, false, isPlain, false);
}

/// Foreground whose blur radius lies between smallest and largest. What lies further back counts as uncovered lens,
/// what is closer still counts as unknown, so the inside of a surface is always solid.
float4 LensGatherNearRange(Texture2D<float4> nearTex, SamplerState pointClamp, float2 uv, float2 layerSize, float smallest, float largest, LensPupilShape S, LensParams L, LensFrame F, bool hasFront)
{
	float maxTexels = LENS_MAX_COC * layerSize.y;
	float2 toUv = float2(1 / L.squeeze, 1) * maxTexels / layerSize;
	float own = nearTex.SampleLevel(pointClamp, LensNearUv(uv, layerSize.y), 0).a;
	float typical = 0, found = 0, widest = 0;
	float wide = S.stretch * LensSquash(largest, -1, S);
	[loop] for (int start = 0; start < 32; start += 4)
	{
		float a[4];
		int n;
		[unroll] for (n = 0; n < 4; n++)
		{
			float2 place = LensTap(start + n, 32) * wide;
			a[n] = nearTex.SampleLevel(pointClamp, LensNearUv(uv + (S.radial * place.x + S.tangent * place.y) * largest * toUv, layerSize.y), 0).a;
		}
		a[0] = start == 0 ? own : a[0];
		[unroll] for (n = 0; n < 4; n++)
		{
			float w = a[n] > smallest && a[n] <= largest ? 1 / (0.02 + sqrt((start + n + 0.5) / 32) * abs(wide)) : 0;
			typical += a[n] * w;
			found += w;
			widest = w > 0 ? max(widest, a[n]) : widest;
		}
	}
	if (found <= 0)
		return 0;
	bool isInside = own > smallest && own <= largest;
	typical = isInside ? own : typical / found;
	float reach = min(widest * max(1.1, 1 + LensAxial(widest, L)), largest);
	S = LensPupilFor(reach, reach, -1, S);

	int taps = LensPupilTaps(reach * maxTexels, S.extent, F.isMoving ? 110 : 520, S);
	float spacing = sqrt(LENS_PI * S.extent.x * S.extent.y / taps);
	float2 extent = S.extent + 0.5 * spacing;
	S.columns = LensPupilColumns(taps, extent, S);
	float rim = (1 + spacing) * (1 + spacing);
	float3 sum = 0, weight = 0;
	float open = 0;
	[loop] for (int i = 0; i < taps; i++)
	{
		float2 p = LensPupilTap(i, taps, S, extent, hasFront);
		if (hasFront && dot(p, p) > rim)
			continue;
		float2 tapUv = LensNearUv(uv + (S.radial * p.x + S.tangent * p.y) * reach * toUv, layerSize.y);
		float4 s = nearTex.SampleLevel(pointClamp, tapUv, 0);
		if (s.a > largest)
			continue;
		bool isForeground = s.a > smallest;
		float scale = reach / max(isForeground ? s.a : typical, 0.375 / maxTexels);
		float soft = max(spacing * min(scale, 1.5), 0.75 * scale / (reach * maxTexels));
		S.squash = LensSquash(reach / scale, -1, S);
		float3 w = LensPupil(p * scale, -1, soft, LensAxial(reach / scale, L), S, L, hasFront, false) * scale * scale;
		if (isForeground)
		{
			float covered = LensCovered(s.a);
			sum += s.rgb / s.a * w * covered;
			weight += w * covered;
			open += w.g * (1 - covered);
		}
		else
			open += w.g;
	}
	if (weight.g <= 1e-4)
		return 0;
	float alpha = weight.g / (weight.g + open);
	return float4(sum / max(weight, 1e-4) * alpha, alpha);
}

/// Premultiplied foreground light as the composite lays it over the image, so that a surface lies under a blurred one the
/// same way whether it belongs to the foreground layer or to the sharp image.
float4 LensNearInScreenLight(float4 light)
{
	return light.a > 1e-4 ? float4(LensToScreenLight(light.rgb / light.a) * light.a, light.a) : 0;
}

/// Step 2, foreground. Premultiplied screen light; a is how much of the lens the foreground covers. A kernel sized for a very close
/// object has no taps left for something just in front of the focus plane, so three ranges of radii are gathered
/// separately and laid over each other.
float4 LensGatherNearWith(Texture2D<float4> nearTex, SamplerState pointClamp, float2 uv, float2 layerSize, float reach, LensParams L, LensFrame F, bool hasFront, bool isAstigmatic)
{
	float maxTexels = LENS_MAX_COC * layerSize.y;
	if (reach * maxTexels < 0.2)
		return 0;
	L = LensSqueezedAt(uv, L, F);
	LensPupilShape S = LensPhotoPupilAt(LensField(uv, F), L, F, isAstigmatic);
	float4 result = 0;
	float largest = reach;
	[loop] for (int range = 0; range < 3 && largest > 0; range++)
	{
		float smallest = range < 2 && largest * maxTexels > 4 ? largest * 0.3 : 0;
		result += (1 - result.a) * LensNearInScreenLight(LensGatherNearRange(nearTex, pointClamp, uv, layerSize, smallest, largest, S, L, F, hasFront));
		largest = smallest;
	}
	return result;
}

float4 LensGatherNear(Texture2D<float4> nearTex, SamplerState pointClamp, float2 uv, float2 layerSize, float reach, LensParams L, LensFrame F)
{
	[branch] if (L.frontStop.x > 0)
		return LensGatherNearWith(nearTex, pointClamp, uv, layerSize, reach, L, F, true, false);
	[branch] if (L.astigmatism > 0)
		return LensGatherNearWith(nearTex, pointClamp, uv, layerSize, reach, L, F, false, true);
	return LensGatherNearWith(nearTex, pointClamp, uv, layerSize, reach, L, F, false, false);
}

/// flareColor: 0 follows the lamp, 1 blue, 2 amber, 3 to 26 are hues in 15 degree steps, 27 is the coating of the look.
float3 LensFlareTint(float3 lamp, LensParams L)
{
	if (L.flareColor < 0.5)
		return lamp * 1.1;
	if (L.flareColor < 1.5)
		return float3(0.1, 0.36, 1.5);
	if (L.flareColor < 2.5)
		return float3(1.45, 0.4, 0.05);
	if (L.flareColor > 26.5)
		return lerp(lamp * 1.1, L.flare.coating.rgb * 1.45, L.flare.coating.a);
	float3 hue = LensHue((L.flareColor - 3) / 24);
	return lerp(0.03, 1, hue) * 0.75 / max(0.35, sqrt(LensLuma(hue)));
}

/// Flare of the DZOFilm Arcana, measured on pan and tilt tests. The line through the lamp is a row of stretched images of
/// the iris. Each travels at its own speed when the lamp moves and shortens when the lens is stopped down, so the line
/// breaks into dashes. Columns: speed, half length wide open in picture heights, light, thickness.
static const float4 LENS_HYBRID_DASH[3][3] = {
	{ float4(0.28, 0.16, 0.8, 1), float4(0.5, 0.094, 0.7, 1), float4(-1.33, 0.546, 0.4, 1) },
	{ float4(0.285, 0.22, 0.34, 1), float4(-0.8, 0.47, 0.035, 2.5), float4(0, 0, 0, 1) },
	{ float4(0.3, 0.6, 0.2, 1.5), float4(-0.6, 0.9, 0.1, 1.5), float4(0, 0, 0, 1) } };
/// Line across the whole picture: light, thickness, distance of the lamp from the axis at which the line goes out.
static const float3 LENS_HYBRID_LINE[3] = { float3(0.45, 1, 0.47), float3(0, 1, 1), float3(0.7, 1.4, 9) };
/// Teal line opposite the lamp: half length, light, thickness.
static const float3 LENS_HYBRID_MIRROR[3] = { float3(0.5, 0.24, 1.1), float3(0.58, 0.22, 1.3), float3(0.95, 0.4, 1.4) };
/// Iris image at the mirrored lamp: half width, half height, light.
static const float3 LENS_HYBRID_IMAGE[3] = { float3(0.022, 0.05, 0.12), float3(0.11, 0.11, 0.05), float3(0.36, 0.13, 0.08) };
/// Haze around the lamp: light, radius; bow of the lines.
static const float3 LENS_HYBRID_HAZE[3] = { float3(0.1, 0.13, 0.06), float3(0.22, 0.34, 0.02), float3(0.24, 0.3, 0) };
/// Faint upright beam through the lamp, seen with blueish lamps only.
static const float LENS_HYBRID_BEAM[3] = { 0.05, 0.04, 0.12 };

/// Open fire is far dimmer than the sun or a spotlight although both clip on screen, and gives this lens hardly any line,
/// only a warm veil. Share of the line and of the veil that a flame keeps, and share of the line at full strength.
static const float3 LENS_HYBRID_FLAME = float3(0.05, 0.3, 0.4);

/// Light across a line: a soft thread for a point, two ridges with a darker middle for the sun.
float LensLineProfile(float y, float isLarge)
{
	float y2 = y * y;
	return lerp(0.95 * exp(-1.5 * y2) + 0.12 * exp(-0.2 * y2), 1.15 * exp(-1.2 * y2 * y2) * (1 - 0.44 * exp(-7 * y2)) + 0.05 * exp(-0.3 * y2), isLarge);
}

/// How the line of the sun fades with the distance from it as a share of the picture width. The curve is steeper than the
/// result on screen, because a line this bright is compressed there. Slightly warmer close to the sun.
float4 LensSunFade(float away)
{
	float fade = 0.085 + 0.915 * exp(-pow(away / 0.212, 1.2));
	return float4(lerp(1, float3(1.03, 0.96, 0.8), exp(-away * away / 0.03)) * fade, fade);
}

/// p and lamp position are relative to the optical axis in picture heights, y down.
float3 LensHybridFlare(float2 p, float2 centre, LensLamp lamp, float ghosts, LensParams L, float aspect)
{
	uint own = L.flareLens - 1;
	float3 haze = LENS_HYBRID_HAZE[own];
	float3 tint = LensFlareTint(lamp.color, L);
	float warmth = smoothstep(0.55, 0.25, lamp.color.b);
	float flame = lamp.flame;
	float wide = max(aspect / 1.7778, 1);
	float bow = haze.z * LensSquares(2 * LENS_HALF_HEIGHT * p).x / (4 * LENS_HALF_HEIGHT * LENS_HALF_HEIGHT);
	if (L.flareColor < 0.5)
		tint = pow(tint, 1 + 0.4 * warmth);
	float isSun = saturate(lamp.strength - 1);
	float thinLine = lerp(1, own == 1 ? 5 : 2.8, isSun) * lerp(1, lerp(LENS_HYBRID_FLAME.x, LENS_HYBRID_FLAME.z, saturate((L.flareGain - 0.55) / 0.35)), flame);
	float3 teal = lerp(thinLine, 1.7, isSun) * lerp(1, 0.15, warmth) * tint * min(tint.g, 1) * float3(0.25, 0.95, 1.15);
	float reach = lerp(0.35, 1.16, L.flareLength);
	float tall = 0.9 * lamp.size * smoothstep(0, 0.03, lamp.size) + 0.6 * lamp.blur * (1 - isSun);
	float isLarge = max(isSun, saturate(tall / 0.02));
	float thick = lerp(0.003 + 0.0015 * isLarge, 0.0068, isSun);
	float dilute = lerp(sqrt(0.0066 / (0.0058 + tall)), 0.0066 / (0.0066 + tall), flame);
	float3 light = 0;
	float3 fade = 1;
	float2 partner = 1;
	[branch] if (isSun > 0 && own != 1)
	{
		float4 sunFade = LensSunFade(abs(p.x - centre.x) / aspect);
		fade = lerp(1, sunFade.rgb, isSun);
		if (own == 2)
			partner = lerp(1, float2(0.4 * sqrt(sunFade.a), 0.95 * sqrt(sqrt(sunFade.a))), isSun);
	}

	float y = p.y - centre.y * (1 + bow);
	[branch] if (abs(y) < 7 * thick)
	{
		float sum = 0;
		[loop] for (int i = 0; i < 3; i++)
		{
			float4 dash = LENS_HYBRID_DASH[own][i];
			float along = saturate((dash.y * reach * L.opening - abs(p.x - dash.x * centre.x)) / (3 * thick * dash.w + 0.03 + 1.5 * min(lamp.size, 0.06)) + 0.5);
			along *= along * (3 - 2 * along);
			sum += along * dash.z * LensLineProfile(y / (thick * dash.w), isSun);
		}
		float3 across = LENS_HYBRID_LINE[own];
		float far = smoothstep(across.z + 0.05, across.z - 0.05, abs(centre.x)) * smoothstep(1.35, 0.5, abs(p.x) / wide / max(reach * lerp(1, L.opening, 0.5), 0.05) * 0.8);
		sum += across.x * far * LensLineProfile(y / (thick * across.y), isSun);
		light = thinLine * tint * sum * dilute * lerp(own == 2 ? 0.17 : 0.28, 1, exp(-abs(p.x - centre.x) / ((own == 2 ? 0.6 : 0.7) * wide))) * fade;
	}

	float3 mirror = LENS_HYBRID_MIRROR[own];
	float m = p.y + centre.y * (1 - bow);
	float2 image = (p + float2(1.05 * centre.x, centre.y)) / LENS_HYBRID_IMAGE[own].xy;
	float fine = 0.0045;
	[branch] if (abs(m) < 3 * fine * mirror.z || all(abs(image) < 1.2))
	{
		float2 q = float2((p.x - 0.9 * centre.x) / (mirror.x * reach * lerp(1, L.opening, 0.5)), m / (fine * mirror.z));
		light += partner.x * ghosts * teal * dilute * mirror.y * exp(-q.y * q.y) * pow(saturate(1.1 - q.x * q.x), 1.8) * (1 + 0.8 * exp(-6 * q.x * q.x));
		float oval = length(image) / L.opening;
		light += partner.y * ghosts * teal * LENS_HYBRID_IMAGE[own].z * lerp(1, 0.8, isSun) * (0.8 * exp(-2.6 * oval * oval) + 0.6 * exp(-40 * oval * oval)) * smoothstep(1.2, 0.8, oval) * smoothstep(0.75, 0.35, abs(centre.x));
	}

	float2 away = p - centre;
	float r2 = dot(away, away);
	float fall = 1 + r2 / (haze.y * haze.y);
	float near = 1 + r2 / pow(0.02 + 1.3 * lamp.size, 2);
	float2 beam = away / float2(0.018, 0.38);
	light += (1 - warmth) * LENS_HYBRID_BEAM[own] * tint * float3(0.08, 0.3, 1) * exp(-dot(beam, beam));
	return light + lerp(1, LENS_HYBRID_FLAME.y, flame) * min(ghosts, 1) * tint * (L.opening * haze.x * lerp(float3(0.55, 0.8, 1.3), float3(1, 0.85, 0.75), max(warmth, 0.38 * isSun)) / (fall * fall) + 0.4 / (near * near));
}

/// Size of a lamp as its streak and glow see it. Those of a fire close to the camera still grow, but do not fill the picture.
float LensFlareWidth(float size)
{
	return size < 0.04 ? size : 0.04 + 0.25 * (size - 0.04);
}

/// Half thickness of the three layers of a streak at normal softness, in picture heights: thread, body, glow around it.
static const float3 LENS_STREAK_THICK = float3(0.0032, 0.0105, 0.036);
static const float3 LENS_STREAK_LIGHT = float3(0.6, 0.8, 0.12);
/// How much the size of the lamp widens each layer.
static const float3 LENS_STREAK_GROWTH = float3(0.14, 0.45, 0.8);
/// Stretched images of the iris that lie over each other and make up the main streak, so that it is a bundle and not a tube.
/// Each slides at its own speed: distance from the row of the lamp, place as a share of that of the lamp, half length, light.
static const int LENS_STREAK_PIECES = 7;
static const float4 LENS_STREAK_PIECE[LENS_STREAK_PIECES] = { float4(-0.0135, 0.78, 0.4, 0.16), float4(0.0165, 0.55, 0.27, 0.17), float4(0.0055, 0.3, 0.33, 0.2), float4(-0.0065, -0.25, 0.42, 0.17),
	float4(0.0095, -0.85, 0.3, 0.13), float4(0.0265, 1.2, 0.2, 0.09), float4(-0.0225, 0.05, 0.16, 0.09) };
/// Short dashes near the lamp's row, in the same order. Two of them always lie one above the other.
static const float4 LENS_STREAK_DASH[4] = { float4(0.034, 0.35, 0.085, 0.2), float4(0.058, 0.33, 0.07, 0.13), float4(-0.03, 0.62, 0.12, 0.13), float4(0.046, -0.42, 0.05, 0.17) };

/// Slow irregular wave between -1 and 1: polish and coating of real glass are never quite even.
float LensStreakWave(float x, float seed)
{
	return 0.5 * sin(7.3 * x + 5 * seed) + 0.3 * sin(17.9 * x - 9 * seed + 1.3) + 0.2 * sin(41 * x + 3 * seed + 2.1);
}

float3 LensStreakSquare(float3 f)
{
	return f * f;
}

/// Light of a lens-shaped streak with pointed ends. d is the distance from its middle, half_ its half length and half thickness.
float LensStreakDash(float2 d, float2 half_)
{
	float u = d.x / half_.x;
	float span = saturate(1 - u * u);
	float y = d.y / (half_.y * (0.5 + 0.5 * span));
	return span * span * exp(-0.5 * y * y);
}

/// Light of a stretched iris image: as bright at its ends as in the middle, with soft blunt ends and one end stronger.
float LensStreakBar(float2 d, float2 half_, float melt)
{
	float u = d.x / half_.x, y = d.y / half_.y;
	return smoothstep(1 + 0.5 * melt, 1 - melt, abs(u)) * (0.75 + 0.25 * clamp(u, -1, 1)) * exp(-0.5 * y * y);
}

/// Colour of the same light with another hue.
float3 LensStreakRecolour(float3 hue, float3 light)
{
	return hue * dot(light, 1) / max(dot(hue, 1), 1e-3);
}

/// How far a lamp shows the own coating of the Arcanas, 0 to 1: on their flashlight tests the streak of a white lamp turns
/// amber and the glow around it teal. A flame has no blue to show it, and a chosen colour replaces it.
float LensArcanaShare(float3 lamp, LensFlareSettings S, LensParams L)
{
	return L.flareLens > 0 ? smoothstep(0.35, 0.85, lamp.b / max(LensMax(lamp), 1e-3)) * saturate(1 - 1.5 * S.coating.a) : 0;
}

/// Colours light takes on inside old glass: on its way along a streak and, as the last one, at the end of it. Rows: the white
/// part of a colour, then red, green, blue, then yellow, cyan, violet.
static const float3 LENS_DRIFT_HALFWAY[7] = { float3(0.48, 0.87, 1), float3(1, 0.24, 0.1), float3(0.6, 0.92, 0.5), float3(0.26, 0.46, 1), float3(1, 0.45, 0.09), float3(0.4, 0.78, 0.94), float3(0.88, 0.38, 0.84) };
static const float3 LENS_DRIFT_END[7] = { float3(0.88, 0.77, 0.66), float3(0.66, 0.26, 0.08), float3(0.62, 0.68, 0.42), float3(0.5, 0.65, 0.8), float3(1, 0.17, 0.05), float3(0.52, 0.66, 0.54), float3(0.95, 0.42, 0.52) };

/// Halfway and last colour of light that starts as color, both as strong as it.
void LensStreakDrift(float3 color, out float3 halfway, out float3 last)
{
	float low = min(color.r, min(color.g, color.b));
	float3 single = max(color - max(color.gbr, color.brg), 0);
	float3 pair = min(color, color.gbr) - low;
	float alone = dot(single, 1), both = dot(pair, 1), moved = min(alone, both);
	single *= 1 - moved / max(alone, 1e-4);
	pair *= 1 + moved / max(both, 1e-4);
	halfway = low * LENS_DRIFT_HALFWAY[0];
	last = low * LENS_DRIFT_END[0];
	[unroll] for (int i = 0; i < 3; i++)
	{
		halfway += single[i] * LENS_DRIFT_HALFWAY[1 + i] + pair[i] * LENS_DRIFT_HALFWAY[4 + i];
		last += single[i] * LENS_DRIFT_END[1 + i] + pair[i] * LENS_DRIFT_END[4 + i];
	}
	halfway = LensStreakRecolour(halfway, color);
	last = LensStreakRecolour(last, color);
}

/// Streaks: the main one through the lamp (S.streak) and the secondary ones, a band opposite the lamp and short dashes (S.side).
/// Uses S.length_, S.softness, S.coating and S.accent. p is the pixel, laid out like lamp.place. Linear light.
float3 LensFlareStreaks(float2 p, LensFlareLamp lamp, float2 halfFrame, LensFlareSettings S, LensParams L)
{
	float drive = lamp.level * lamp.share;
	float size = LensFlareWidth(lamp.size + lamp.blur);
	float soft = exp2((S.softness < 0.5 ? 2 : 4) * (S.softness - 0.5));
	float girth = max(soft * S.streakSize, 0.33);
	float3 thick = sqrt(LensStreakSquare(LENS_STREAK_THICK * girth) + LensStreakSquare(LENS_STREAK_GROWTH * size * S.streakSize));
	float dilute = pow(soft, -0.4) * pow(LENS_STREAK_THICK.y * girth / thick.y, 0.25);
	float fine = 0.0035 * max(soft, 1) * max(S.streakSize, 0.7) + 0.06 * size;
	float3 own = lamp.color;
	float3 coated = lerp(own, S.coating.rgb * (0.35 + 0.65 * dot(own, 1.0 / 3)), S.coating.a);
	float isWarm = smoothstep(-0.1, 0.4, coated.r - coated.b);
	float aged = lerp(1 - isWarm, 1, S.coating.a);
	float inwards = -lamp.place.x / (abs(lamp.place.x) + 0.15);
	float2 d = p - lamp.place;
	float side = inwards * tanh(5 * d.x);
	float3 between = coated, end = coated * float3(1, 0.62, 0.4), far = 0;
	float cloud = 0;
	[branch] if (aged > 0)
	{
		float3 halfway, last;
		LensStreakDrift(LensStreakRecolour(lerp(own, S.coating.rgb, min(1.6 * S.coating.a, 1)), coated), halfway, last);
		float kept = S.look > 1 ? S.coating.a : 0;
		halfway = lerp(halfway, coated, 0.8 * kept);
		last = lerp(last, LensStreakRecolour(0.03 + S.accent * lerp(1, S.accent, 0.65 * S.accent.r * S.accent.r), coated), 0.8 * kept);
		last *= 1 - float3(0.32, 0, -0.32) * side * (1 - S.coating.a);
		far = lerp(halfway, last, 0.6);
		between = lerp(coated, halfway, aged);
		end = lerp(end, last, aged);
		cloud = LensStreakWave(0.8 * p.x - 0.3 * lamp.place.x + 0.5 * d.y, 1.5 * lamp.place.y + 0.7);
	}
	float3 light = 0;

	[branch] if (S.streak > 0 && abs(d.y) < 4 * thick.z)
	{
		float reach = max(0.62 * S.length_, 0.03) * (0.45 + 0.55 * lamp.level) * (1 + 0.35 * abs(lamp.place.x) / halfFrame.x) * (1 + 0.35 * side);
		float blunt = 0.004 + 0.5 * size;
		float t = max(sqrt(d.x * d.x + blunt * blunt) - blunt, 0) / reach * (1 + 0.3 * aged * cloud);
		float fall = exp(-t * t / 1.4) / (1 + pow(t / 0.16, 1.4));
		float wave = LensStreakWave(p.x - 0.4 * lamp.place.x, lamp.place.x) * smoothstep(0, 0.35, t);
		float thin = 1 - 0.55 * smoothstep(0, 1.6, t);
		float3 y = d.y / (thick * thin * (1 + 0.2 * wave));
		float3 layers = LENS_STREAK_LIGHT * float3(pow(fall, 1.8), fall, pow(fall, 0.6)) * exp(-0.5 * y * y);
		float3 color = lerp(lerp(coated, between, smoothstep(0.2 * S.coating.a, 0.22 + 0.5 * S.coating.a, t)), end, smoothstep(lerp(0.25, 0.12 + 0.15 * S.coating.a, aged), lerp(1, 0.7, aged), t));
		float3 hot = lerp(color, lerp(own, LensMax(own), 0.5), 0.7 * exp(-t / 0.1));
		float parted = 0.28 * smoothstep(0.03, 0.5, t);
		float3 split = (d.y / thick.y - 0.5 * aged * cloud * smoothstep(0, 0.25, t)) / (thin * (1 + 0.45 * aged * cloud * smoothstep(0, 0.25, t))) + float3(-parted, 0, parted);
		float3 body = LENS_STREAK_LIGHT.y * fall * exp(-0.5 * split * split);
		float torn = lerp(1, pow(max(0.78 + 0.7 * cloud + 0.2 * wave, 0.25), max(S.streak - 0.25, 1)), aged * smoothstep(0.02, 0.2, t));
		float3 sum = hot * (layers.x * (1 + 0.15 * wave) * lerp(1, 0.45, aged * smoothstep(0, 0.3, t)) + body * (1 + 0.45 * wave)) * torn + color * layers.z * lerp(1, torn, 0.6);
		[unroll] for (int i = 0; i < LENS_STREAK_PIECES; i++)
		{
			float4 piece = LENS_STREAK_PIECE[i];
			float2 at = float2(p.x - piece.y * lamp.place.x, d.y - piece.x * (thick.y / LENS_STREAK_THICK.y));
			sum += torn * lerp(color, i % 2 ? between : end, 0.6) * piece.w * min(2 * S.length_, 1) * exp(-1.7 * t) * LensStreakBar(at, float2(piece.z * reach / 0.62 + 0.02, max((0.42 + 0.13 * (i % 4)) * thick.y, 0.0042)), 0.6 + 0.35 * aged);
		}
		float upright = (sqrt(d.y * d.y + blunt * blunt) - blunt) / (0.02 + 0.012 * S.length_ + 0.35 * size);
		float x = d.x / (1.1 * thick.y * (1 - 0.45 * smoothstep(0, 1.5, upright)));
		sum += 0.26 * lerp(coated, hot, exp(-upright)) * exp(-0.5 * x * x - upright * upright) / (1 + 2 * upright);
		light = drive * S.streak * sum;
	}

	[branch] if (S.side > 0)
	{
		float3 accent = LensStreakRecolour(S.accent * lerp(own * own, 1, S.coating.a), coated);
		float3 tone = lerp(lerp(coated, accent, 0.6 - 0.4 * isWarm * (1 - S.coating.a)), far, aged);
		float stretch = (0.5 + 0.5 * lamp.level) * (0.3 + 0.7 * S.length_);
		float row = -lamp.place.y * (1 + 0.5 * S.ghostShift);
		float2 at = float2(p.x + 0.55 * lamp.place.x * (1 + S.ghostShift), p.y - row);
		float broad = sqrt(0.034 * 0.034 * girth * girth + 0.09 * size * size);
		float wave = 1 + 0.4 * LensStreakWave(p.x + 0.3 * lamp.place.x, lamp.place.x);
		float apart = 0.25 + 0.75 * smoothstep(0.03, 0.14, abs(row - lamp.place.y));
		float3 along = lerp(between, tone, saturate(0.5 + at.x / (1.3 * stretch)));
		float3 sum = 0.075 * along * wave * LensStreakDash(at, float2(0.9 * stretch, broad));
		sum += 0.1 * tone * apart * LensStreakBar(at - float2(0.3 * stretch, 0.004), float2(0.34 * stretch, 1.7 * fine), 0.8);
		sum += 0.07 * along * apart * LensStreakBar(at + float2(0.42 * stretch, 0.006), float2(0.22 * stretch, 2.1 * fine), 0.8);
		float2 image = float2(p.x + 0.95 * lamp.place.x * (1 + S.ghostShift), p.y - row);
		float2 flat_ = image / float2(0.06 + size, 0.0115 * max(girth, 0.6) + 0.12 * size), spot = (image + float2(0.012, 0.016)) / (0.009 * max(soft, 0.8) + 0.1 * size);
		sum += apart * (0.24 * tone * exp(-1.4 * dot(flat_, flat_)) + 0.24 * lerp(own, coated, 0.5) * exp(-dot(spot, spot)));
		[unroll] for (int i = 0; i < 4; i++)
		{
			float4 dash = LENS_STREAK_DASH[i];
			at = float2(p.x - dash.y * lamp.place.x, p.y - lamp.place.y * (1 - 0.12 * dash.y) - dash.x);
			sum += tone * dash.w * (1 - 0.35 * aged) * LensStreakBar(at, float2(dash.z * stretch, (1.5 + aged) * fine), 0.45 + 0.5 * aged);
		}
		light += drive * min(lamp.share, 1.2) * S.side * sum * (1 + 0.5 * aged * cloud);
	}
	return light * dilute;
}

/// Shape of the reflections with straight sides: that of the iris when it is not round, otherwise a hexagon. The Arcanas have
/// a round iris and keep it unless one of the other looks is chosen.
LensParams LensChainIris(LensFlareSettings S, LensParams L)
{
	if (L.shape < 0.5 && L.curvature > 0.99 && S.look != 1 && (S.look > 1 || L.flareLens == 0))
	{
		L.blades = 6;
		L.curvature = 0.42 - 0.3 * S.ghostSharp;
		L.rotation = 0.18;
	}
	return L;
}

/// Tints a reflection: the colour of the lamp mixed with the chosen coating, seen through the coating of one surface. The light
/// of a flame has little green and blue to reflect, so its ghosts stay amber and rose.
float3 LensChainTint(float3 coat, float3 lamp, LensFlareSettings S)
{
	float3 chosen = S.coating.rgb * (0.35 + 0.65 * dot(lamp, 1 / 3.0));
	float warmth = saturate(1 - lamp.b / max(lamp.r, 1e-3));
	coat = 0.2 + 0.8 * coat;
	float3 flame = lerp(coat, float3(1, 0.85, 0.8), 0.65 * warmth);
	[branch] if (warmth >= 0.5 && S.coating.a <= 0)
		return flame * lamp;
	float turn = 0.5 + 0.5 * sin(23 * coat.r + 17 * coat.g);
	float3 dusty = lerp(float3(coat.r, max(coat.g, 0.8 * coat.b), coat.b), dot(coat, 1.0 / 3), 0.25) * lerp(float3(1.25, 0.98, 0.6), float3(0.75, 1, 0.95), turn);
	float3 halfway, last;
	LensStreakDrift(chosen, halfway, last);
	return lerp(lerp(dusty, flame, smoothstep(0.25, 0.5, warmth)) * lamp, dusty * lerp(halfway, last, turn), min(1.1 * S.coating.a, 0.9));
}

/// Light of the ghosts beside the streaks.
static const float LENS_CHAIN_LIGHT = 1.3;

/// Two numbers from -1 to 1 for an element of a chain. They must not depend on the lamp: lamps change places in the list.
float2 LensChainDice(int element, int set_)
{
	return 2 * frac(sin(element * float2(12.9898, 39.346) + set_ * float2(78.233, 11.135)) * 43758.5453) - 1;
}

/// Ghosts (S.ghosts): reflections of the lamp between the glass surfaces, on both sides of the axis. The chain, its variation,
/// size, contour and blur are in S.ghostSet, S.variation, S.ghostSize, S.ghostSharp and S.ghostBlur; S.coating tints it and the
/// shape of the iris is in L. Many equal lamps get short chains, a leading lamp the whole one. Elements off the line through the
/// lamp are those that the cylinders of an anamorphic lens bend only sideways.
float3 LensFlareGhosts(float2 p, LensFlareLamp lamp, float2 halfFrame, LensFlareSettings S, LensParams L)
{
	float share = min(lamp.share, 1.2);
	float drive = max(share * share * pow(max(lamp.level, 0), 1.3) - 0.002, 0) * S.ghosts * LENS_CHAIN_LIGHT;
	if (drive <= 0)
		return 0;
	int set_ = min(S.ghostSet, 7u);
	float size_ = S.ghostSize, sharp = S.ghostSharp, blur = S.ghostBlur, variation = S.variation;
	float apart = exp2(S.ghostShift);
	float crisp = max(2 * sharp - 1, 0), dull = max(1 - 2 * sharp, 0);
	float special = min(variation, 1), wild = max(variation - 1, 0);
	float iris = lerp(1, L.opening, 0.6);
	float spreadLamp = 0.0225 * (1 - exp(-(lamp.size + lamp.blur) / 0.045));
	float oval = min((L.squeeze - 1) / 0.9, 1.6);
	float outside = length(lamp.place) / length(halfFrame);
	float2 swing = float2(1 - smoothstep(0.3, 0.7, outside), smoothstep(0.35, 0.8, outside));
	drive *= lerp(0.4, 1, smoothstep(0, 0.25, length(lamp.place)));
	LensParams sides = LensChainIris(S, L);
	float offAxis = max(length(lamp.place), 1e-4);
	float beside = abs(p.x * lamp.place.y - p.y * lamp.place.x) / offAxis - 0.05 - 0.1 * blur - (0.1 * variation + 0.14 * wild) * apart * offAxis;
	float widest = 2.4 * size_ * exp2(0.6 * wild) * (1 + blur);
	float3 light = 0;
	[loop] for (int i = 0; i < LENS_CHAIN_MOST; i++)
	{
		int own = LENS_CHAIN_SETS[set_ * LENS_CHAIN_MOST + i];
		if (own < 0)
			break;
		float4 kind = LENS_CHAIN_POOL[4 * own + 3];
		[branch] if (lamp.share <= 0.8 * kind.w)
			continue;
		float4 a = LENS_CHAIN_POOL[4 * own];
		[branch] if (beside > widest * a.z * max(a.w, 1))
			break;
		float4 b = LENS_CHAIN_POOL[4 * own + 1];
		float2 dice = LensChainDice(own, set_) * wild;
		float middle = 0.5 * (a.x + a.y);
		float2 place = -(middle + (a.xy - middle) * variation + 0.1 * dice) * apart * lamp.place;
		float2 half_ = a.z * size_ * exp2(0.6 * dice.x) * iris * float2(pow(a.w, oval), 1);
		float grown = (spreadLamp + 0.055 * blur * sqrt(blur)) * half_.y / (half_.y + 0.025);
		float2 size = half_ + grown;
		float2 q = (p - place) / size;
		float r = length(q);
		float soft = grown / size.y;
		bool isRing = kind.x == 1, isBar = kind.x == 4;
		float width = isRing ? b.x * (1 - 0.4 * crisp) * (1 + 1.5 * dull) + 0.36 * blur + 0.6 * soft : 0.2;
		[branch] if (r < 1.2 + 2.5 * width)
		{
			float4 c = LENS_CHAIN_POOL[4 * own + 2];
			float away = max(length(place), 1e-3);
			float2 out_ = place / away;
			float outwards = dot(q, out_);
			float shaped = kind.y > 0 && r > 1e-4 ? r / LensOutline(q, sides) : r;
			float3 rgb = shaped * (1 + c.w * (1 + wild) * float3(-1, 0, 1));
			float edge = clamp(lerp(lerp(b.x, min(b.x, 0.16), crisp), 1, dull) + 0.9 * blur + 0.5 * soft, min(max(0.16, 0.0055 / size.y), 1), 1);
			float rim = b.y * (1 + 0.5 * crisp) * (1 - 0.8 * dull) * (1 - 0.7 * blur);
			float3 body = smoothstep(1 + 0.35 * edge, 1 - edge, rgb) * lerp(1 - 0.55 * saturate(rgb * rgb), 0.38 + 0.62 * min(rgb * rgb * rgb, 1.2), saturate(rim));
			float3 tint = LensChainTint(c.rgb, lamp.color, S);
			[branch] if (isRing)
			{
				float3 across = (rgb - 1) / width;
				body = exp(-across * across) * pow(b.x / width, 0.7) * pow(saturate(0.5 + 0.5 * outwards / max(r, 1e-3)) + 1e-4, b.z * (a.z > 0.3 ? max(special, 0.6) : special));
			}
			else if (isBar)
			{
				float span = saturate(1 - 0.55 * q.x * q.x);
				float y = q.y / ((0.4 + 0.6 * span) * (1 + 0.5 * dull + 0.8 * blur - 0.45 * crisp));
				body = span * span * exp(-1.6 * y * y);
			}
			else
			{
				[branch] if (kind.x == 2)
					body *= lerp(1, 0.07 + 0.93 * smoothstep(0.62 - 0.3 * edge, 1.02 + 0.5 * edge, length(q - b.z * out_)), special);
				else if (kind.x == 3)
				{
					float2 turned = q - 0.5 * b.z * min(away, 0.8) * out_;
					turned = float2(dot(turned, out_), dot(turned, float2(-out_.y, out_.x)));
					turned = float2(0.94 * turned.x + 0.34 * turned.y, 0.94 * turned.y - 0.34 * turned.x);
					float2 arms = pow(abs(turned) + 0.004, 0.55);
					float core = (arms.x + arms.y) / (0.86 * (1 - 0.25 * crisp) * (1 + 0.8 * dull + 1.2 * blur));
					float hair = (r - 0.97) / (0.05 + 0.5 * soft + 0.3 * blur + 0.1 * dull);
					body = lerp(0.4 * body, 1.5 * exp(-core * core * core) * smoothstep(1.05, 0.5, r) + 0.16 * body + 0.22 * exp(-hair * hair), special);
				}
				body *= max(1 + 0.35 * outwards, 0) * (1 - smoothstep(0.3, 0.75, away) * smoothstep(0.1, 1.1, outwards));
				tint = lerp(tint, 0.35 * dot(tint, 1 / 3.0) + 0.65 * tint.brg, 0.55 * special * saturate(0.5 + 0.5 * dot(q, float2(-out_.y, out_.x))) * smoothstep(0.02, 0.04, a.z));
			}
			float trigger = kind.z == 0 ? 1 : lerp(1, 0.35 + 0.95 * (kind.z > 0 ? swing.y : swing.x), special);
			light += body * tint * b.w * exp2(0.8 * dice.y) * trigger * pow(size_, -0.7) * sqrt(half_.x * half_.y / (size.x * size.y)) * smoothstep(0.8 * kind.w, 0.8 * kind.w + 0.35, lamp.share);
		}
	}
	return light * drive;
}

/// How far into the picture light still counts as light at the border, in picture heights. Listed lamps fade in over the same way.
static const float LENS_BURST_BAND = 0.1;

bool LensBurstIsBorderTexel(int2 texel, float2 layerSize)
{
	return texel.y < LENS_LAMP_ROWS && texel.x >= (int)layerSize.x - LENS_BURST_COLUMNS;
}

/// x is the first source of a side, y how many it has. Sides: top, bottom, left, right.
int2 LensBurstSide(int side)
{
	return side < 2 ? int2(5 * side, 5) : int2(10 + 3 * (side - 2), 3);
}

/// Place in the finished picture, along is 0 to 1 on the side and depth the way inwards in picture heights.
float2 LensBurstPlace(int side, float along, float depth, float aspect)
{
	float2 at = side < 2 ? float2(along, depth) : float2(depth / aspect, along);
	return side % 2 == 0 ? at : (side < 2 ? float2(at.x, 1 - at.y) : float2(1 - at.x, at.y));
}

/// First pass: light at one part of the border as colour times 0 to 1, and in a its place along the side. Neighbouring parts
/// overlap and add up to one, so a lamp that slides along the border hands over without a step. A border that is bright over
/// a large part is sky or a wall and counts little. By day sunlit ground is as bright as a lamp, so nothing counts.
float4 LensBurstBorder(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, int2 texel, float2 layerSize, float4 about, LensParams L, LensFrame F)
{
	if (L.flare.strength * L.flare.glow <= 0)
		return 0;
	int index = 2 * (texel.x - (int)layerSize.x + LENS_BURST_COLUMNS) + texel.y;
	int side = index < 10 ? index / 5 : 2 + (index - 10) / 3;
	int2 parts = LensBurstSide(side);
	float node = index - parts.x, last = parts.y - 1;
	float aspect = F.size.x / F.size.y;
	float frame = 0;
	int i;
	[loop] for (i = 0; i < 96; i++)
		frame += min(LensLuma(LensFromDisplay(LensPlain(sceneTex.SampleLevel(linearClamp, (float2(i % 12, i / 12) + 0.5) / float2(12, 8), 0).rgb, F.tone, 1))), 3) / 96;
	float cutoff = clamp(6 * frame, 0.3, 5);

	float filled = 0;
	[loop] for (i = 0; i < 160; i++)
	{
		float way = (i + 0.5) / 80 * (1 + aspect);
		float2 at = way < 2 * aspect ? LensBurstPlace((int)(way / aspect), frac(way / aspect), 0.02, aspect) : LensBurstPlace(2 + (int)(way - 2 * aspect), frac(way), 0.02, aspect);
		filled += smoothstep(0, cutoff, LensLampLight(LensFromDisplay(LensPlain(sceneTex.SampleLevel(linearClamp, LensWarp(at, L.distortion, F), 0).rgb, F.tone, 1)), cutoff)) / 160;
	}

	float length_ = side < 2 ? aspect : 1;
	const int2 steps = int2(192, 16);
	float3 light = 0;
	float2 place = float2(0, 1e-6);
	[loop] for (int y = 0; y < steps.y; y++)
	{
		float depth = (y + 0.5) / steps.y * LENS_BURST_BAND;
		float close = 1 - smoothstep(0, LENS_BURST_BAND, depth);
		[loop] for (int start = 0; start < steps.x; start += 8)
		{
			float3 display[8];
			[unroll] for (i = 0; i < 8; i++)
				display[i] = sceneTex.SampleLevel(linearClamp, LensWarp(LensBurstPlace(side, (node + 2 * (start + i + 0.5) / steps.x - 1) / last, depth, aspect), L.distortion, F), 0).rgb;
			LensPlainRow(display, F.tone, 1);
			[unroll] for (i = 0; i < 8; i++)
			{
				float along = (node + 2 * (start + i + 0.5) / steps.x - 1) / last;
				if (along < 0 || along > 1)
					continue;
				float beside = 1 - smoothstep(0, LENS_BURST_BAND, min(along, 1 - along) * length_);
				float3 c = LensFromDisplay(display[i]);
				float shine = LensLampLight(c, cutoff);
				float w = (1 - abs(along * last - node)) * close * close / (close + beside) * shine / (1 + shine) * max(LensLampTrust(display[i]), 0.5);
				light += w * c / max(LensMax(c), 1e-4);
				place += w * float2(along, 1);
			}
		}
	}
	float flux = place.y * 2 / last * length_ * LENS_BURST_BAND / (steps.x * steps.y);
	float energy = flux / 0.0008 * exp2(5 * (L.flare.sensitivity - 0.5));
	float day = about.x;
	float held = (1 - day) / ((1 + filled * filled / 0.015) * (1 + frame / 0.15));
	return float4(light / max(LensMax(light), 1e-6) * held * energy / (1 + energy), place.x / place.y);
}

/// Factor for blurred sizes: half at softness 0, 1 in the middle, four times at 1.
float LensBurstSoft(LensFlareSettings S)
{
	return pow(S.softness < 0.5 ? 2 : 4, 2 * S.softness - 1);
}

/// Colour of the glass around a lamp: its own mixed with the coating.
float3 LensBurstTint(float3 lamp, LensFlareSettings S)
{
	return lerp(lamp, S.coating.rgb * (0.35 + 0.65 * dot(lamp, 1.0 / 3)), S.coating.a);
}

/// Glow and veil of a lamp with half height size, d away from it. A trace of noise keeps the long gradient free of steps.
float3 LensBurstHaze(float2 d, float size, float3 lamp, LensFlareSettings S)
{
	float r = length(d / float2(1.3, 1));
	float noise = 0.96 + 0.08 * frac(sin(dot(d, float2(1291.7, 7823.3))) * 4375.85);
	float3 light = 0.15 * exp(-r / (0.05 * sqrt(LensBurstSoft(S)) + LensFlareWidth(size))) * lamp;
	return noise * (light + (0.024 * exp(-r / 0.2) + 0.0006) * lerp(lamp, LensBurstTint(lamp, S), 0.5));
}

/// Rays of the iris around a lamp. Every straight edge throws two opposite rays, so an odd number of blades gives twice as many.
/// Round blades leave only a hint of them wide open and show their corners when the lens is stopped down.
float3 LensBurstRays(float2 d, float r, float size, float level, LensFlareSettings S, LensParams L)
{
	float corners = L.shape < 0.5 ? L.blades : L.shape < 1.5 ? 5 : L.shape < 2.5 ? 4 : 6;
	float straight = L.shape < 0.5 ? 1 - L.curvature : 1;
	float strength = 0.15 + 0.85 * saturate(1.2 * straight + 0.9 * (1 - L.opening));
	float sector = 2 * LENS_PI / corners;
	float rays = corners * (1 + frac(0.5 * corners) * 2);
	float between = 2 * LENS_PI / rays;
	float turn = (atan2(d.y, d.x) - LENS_PI * 0.5 + (L.rotation - 0.5) * sector) / between;
	float ray = floor(turn + 0.5);
	float off = turn - ray;
	ray -= rays * floor(ray / rays + 0.001);
	float thick = max(0.0045 * LensBurstSoft(S), 0.0034) * sqrt(1 + 400 * size * size);
	float parted = smoothstep(0, 4 * thick / between, r);
	float reach = (0.05 + 1.2 * min(size, 0.08)) * (0.5 + level) * lerp(1.7, 1, L.opening) * lerp(1, 0.65 + 0.7 * frac(sin(ray * 12.9898 + 1) * 437.585), parted);
	thick *= lerp(0.6, 1, exp(-r / reach));
	float y = r * sin(off * between) / thick;
	float apart = 1 - 4 * off * off;
	float3 along = r / (reach * float3(1.12, 1, 0.88));
	return strength * 0.8 / (1 + size / 0.06) * exp(-0.5 * y * y) * lerp(1, apart * apart, parted) * exp(-along) / (1 + 2 * along * along);
}

/// Haze of the light at the border. Loads the sources of LensBurstBorder once for every pixel, whatever the number of lamps.
float3 LensBurstOutside(Texture2D<float4> nearResult, float2 p, float2 halfFrame, LensFlareSettings S)
{
	[branch] if (S.glow <= 0)
		return 0;
	float2 layerSize;
	nearResult.GetDimensions(layerSize.x, layerSize.y);
	float3 light = 0;
	float total = 0;
	[loop] for (int side = 0; side < 4; side++)
	{
		int2 parts = LensBurstSide(side);
		[loop] for (int i = parts.x; i < parts.x + parts.y; i++)
		{
			float4 source = nearResult.Load(int3((int)layerSize.x - LENS_BURST_COLUMNS + i / 2, i % 2, 0));
			float level = LensMax(source.rgb);
			[branch] if (level > 1e-3)
			{
				float2 d = p - (LensBurstPlace(side, source.a, -0.015, 2 * halfFrame.x) - 0.5) * float2(2 * halfFrame.x, 1);
				total += level;
				light += level * LensBurstHaze(d, 0.02, source.rgb / level, S);
			}
		}
	}
	return 0.75 * light * S.glow / max(total, 1);
}

/// Star burst of the iris blades and the glow close to the lamp (S.glow). Uses S.softness; blades and L.opening shape the star.
float3 LensFlareStar(float2 p, LensFlareLamp lamp, float2 halfFrame, LensFlareSettings S, LensParams L)
{
	float level = min(lamp.level, 1);
	float size = lamp.size + lamp.blur;
	float2 d = p - lamp.place;
	float r = length(d / float2(1.3, 1));
	float soft = LensBurstSoft(S);
	[branch] if (S.glow * level * lamp.share <= 0 || r > 0.7 + 4 * size)
		return 0;
	float width = LensFlareWidth(size);
	float3 light = lamp.color * 0.6 * exp(-pow(r / (0.01 * soft + 1.1 * width), 1.3));
	float around = r / (0.018 * sqrt(soft) + 1.4 * width);
	light += lerp(lamp.color, LensMax(lamp.color), 0.3) * lerp(float3(1, 0.3, 0.1), float3(0.62, 0.9, 0.95), LensArcanaShare(lamp.color, S, L)) * 0.22 * exp(-around * sqrt(around));
	light += LensBurstRays(d, r, size, level, S, L) * lerp(LensBurstTint(lamp.color, S), 1, 0.35 * exp(-r / 0.03));
	return light * S.glow * level * lamp.share;
}

/// Haze around the lamp and the veil over the whole picture (S.glow). Far from the lamp at most 0.01 of light for each lamp.
float3 LensFlareVeil(float2 p, LensFlareLamp lamp, float2 halfFrame, LensFlareSettings S, LensParams L)
{
	return lerp(1, float3(0.85, 0.97, 1), LensArcanaShare(lamp.color, S, L)) * S.glow * min(lamp.level, 1) * lamp.share * LensBurstHaze(p - lamp.place, lamp.size + lamp.blur, lamp.color, S);
}

/// A position in the frame of an anamorphic lens that is turned around the optical axis, where its streaks are horizontal.
float2 LensPlaceTurn(float2 p, float2 axis)
{
	return float2(p.x * axis.x + p.y * axis.y, p.y * axis.x - p.x * axis.y);
}

/// Part of its streaks and ghosts a lamp keeps beside the leading one, 0 to 1. Weaker lamps only glow: a chandelier gets one or
/// two streaks and sparks get none. It compares levels, because the share of a lamp may be split over several entries.
float LensPlaceLeads(float level, float lead)
{
	return max(1.02 * pow(saturate(level / max(lead, 1e-4)), 2.2) - 0.02, 0);
}

/// Streaks and ghosts of a lamp at their chosen place. The glow and the veil stay on the lamp, so that the picture still
/// tells where the light is.
float3 LensPlaceChain(float2 p, LensFlareLamp lamp, float2 halfFrame, LensFlareSettings S, LensParams L)
{
	if (lamp.isTorch)
		S.coating.a *= S.torchCoating;
	L.flare = S;
	float2 moved = p - S.shift * halfFrame;
	float3 light = LensFlareGhosts(moved, lamp, halfFrame, S, L);
	lamp.place = LensPlaceTurn(lamp.place, S.streakAxis);
	float2 turnedFrame = float2(dot(halfFrame, abs(S.streakAxis)), dot(halfFrame.yx, abs(S.streakAxis)));
	return light + LensFlareStreaks(LensPlaceTurn(moved, S.streakAxis), lamp, turnedFrame, S, L);
}

/// The share of a lamp levels off for bright lamps. The light of the flashlight has to follow its slider from 0 to 2 instead.
float LensPlaceDimmer(LensFlareLamp lamp, LensFlareSettings S)
{
	return lamp.isTorch ? S.torch : 1;
}

/// The one place that calls the flare elements: with every listed lamp and with the flashlight, which needs no lamp in the
/// picture. uv is a position of the finished picture, so the glass does not bend them.
float3 LensFlareElements(Texture2D<float4> nearResult, float2 uv, LensParams L, LensFrame F)
{
	LensFlareSettings S = L.flare;
	[branch] if (S.strength <= 0 || nearResult.Load(int3(LENS_LAMPS, 0, 0)).x <= 0)
		return 0;
	S.coating.rgb = lerp(S.coating.rgb, dot(S.coating.rgb, 1.0 / 3), 0.2 * smoothstep(0, 0.5, S.coating.b - S.coating.r));
	float2 aspect = float2(F.size.x / F.size.y, 1);
	float2 layerSize;
	nearResult.GetDimensions(layerSize.x, layerSize.y);
	int first = LensSelGridOf(layerSize).first;
	float3 about = nearResult.Load(int3(first + LENS_LAMPS, 0, 0)).xyz;
	int count = min((int)about.x, LENS_LAMPS);
	float2 p = (uv - 0.5) * aspect;
	float3 light = 0;
	[loop] for (int i = 0; i <= count; i++)
	{
		LensFlareLamp lamp;
		if (i < count)
			lamp = LensSelLoad(nearResult, first + i, aspect);
		else
		{
			lamp = LensSelTorch(S, aspect);
			lamp.share = LensSelShare(lamp.level, lamp.share, about.yz);
		}
		if (lamp.level * lamp.share <= 0)
			continue;
		float leads = lamp.isTorch ? 1 : LensPlaceLeads(lamp.level, about.y);
		[branch] if (leads * lamp.share > 0.001)
			light += LensPlaceDimmer(lamp, S) * leads * LensPlaceChain(p, lamp, 0.5 * aspect, S, L);
		light += LensPlaceDimmer(lamp, S) * (LensFlareStar(p, lamp, 0.5 * aspect, S, L) + LensFlareVeil(p, lamp, 0.5 * aspect, S, L));
	}
	light += LensBurstOutside(nearResult, p, 0.5 * aspect, S);
	return light * S.strength * S.exposed;
}

/// Step 3: tent matched to the tap spacing, which removes what is left of the tap pattern. radius is in layer texels.
float4 LensSmooth(Texture2D<float4> layerTex, SamplerState linearClamp, float2 uv, float2 layerSize, float radius, int limit, float firstRow, LensParams L)
{
	float spacing = radius * sqrt(LENS_PI / LensTaps(radius, limit, L.frontStop.x > 0));
	float reach = (L.frontStop.x > 0 ? 1.15 : 0.8) * (spacing - 0.75);
	if (reach < 0.1)
		return layerTex.SampleLevel(linearClamp, float2(uv.x, max(uv.y, firstRow / layerSize.y)), 0);
	float4 sum = 0;
	float weight = 0;
	[unroll] for (int y = -2; y <= 2; y++)
		[unroll] for (int x = -2; x <= 2; x++)
		{
			float w = (3 - abs(x)) * (3 - abs(y));
			float2 at = uv + float2(x / sqrt(L.squeeze), y) * 0.5 * reach / layerSize;
			at.y = max(at.y, firstRow / layerSize.y);
			sum += layerTex.SampleLevel(linearClamp, at, 0) * w;
			weight += w;
		}
	return sum / weight;
}

float4 LensBicubic(Texture2D<float4> tex, SamplerState linearClamp, float2 uv, float2 size)
{
	float2 p = uv * size - 0.5;
	float2 f = frac(p);
	float2 base = p - f;
	float2 f2 = f * f, f3 = f2 * f;
	float2 w0 = (1 - f) * (1 - f) * (1 - f) / 6;
	float2 w1 = (4 - 6 * f2 + 3 * f3) / 6;
	float2 w3 = f3 / 6;
	float2 w2 = 1 - w0 - w1 - w3;
	float2 g0 = w0 + w1, g1 = w2 + w3;
	float2 a = (base - 0.5 + w1 / g0) / size;
	float2 b = (base + 1.5 + w3 / g1) / size;
	return g0.y * (g0.x * tex.SampleLevel(linearClamp, a, 0) + g1.x * tex.SampleLevel(linearClamp, float2(b.x, a.y), 0))
		+ g1.y * (g0.x * tex.SampleLevel(linearClamp, float2(a.x, b.y), 0) + g1.x * tex.SampleLevel(linearClamp, b, 0));
}

float3 LensCatmullRom(Texture2D<float4> tex, SamplerState linearClamp, float2 uv, float2 size)
{
	float2 p = uv * size;
	float2 c = floor(p - 0.5) + 0.5;
	float2 f = p - c;
	float2 w0 = f * (-0.5 + f * (1 - 0.5 * f));
	float2 w1 = 1 + f * f * (-2.5 + 1.5 * f);
	float2 w2 = f * (0.5 + f * (2 - 1.5 * f));
	float2 w3 = f * f * (-0.5 + 0.5 * f);
	float2 w12 = w1 + w2;
	float2 p0 = (c - 1) / size, p3 = (c + 2) / size, p12 = (c + w2 / w12) / size;
	float3 mid = tex.SampleLevel(linearClamp, p12, 0).rgb;
	float3 sum = mid * w12.x * w12.y
		+ tex.SampleLevel(linearClamp, float2(p12.x, p0.y), 0).rgb * w12.x * w0.y
		+ tex.SampleLevel(linearClamp, float2(p0.x, p12.y), 0).rgb * w0.x * w12.y
		+ tex.SampleLevel(linearClamp, float2(p3.x, p12.y), 0).rgb * w3.x * w12.y
		+ tex.SampleLevel(linearClamp, float2(p12.x, p3.y), 0).rgb * w12.x * w3.y;
	float total = w12.x * w12.y + w12.x * w0.y + w0.x * w12.y + w3.x * w12.y + w12.x * w3.y;
	return clamp(sum / total, mid * 0.5, mid * 1.5 + 0.02);
}

/// Smoothly enlarged half resolution background, only from texels with a blur radius between least and most. a is 0 where there are none.
float4 LensLayerBetween(Texture2D<float4> farResult, SamplerState pointClamp, float2 uv, float2 layerSize, float least, float most)
{
	float2 place = uv * layerSize;
	float4 sum = 0;
	[unroll] for (int i = 0; i < 16; i++)
	{
		float2 at = floor(place - 0.5) + int2(i % 4, i / 4) - 0.5;
		float4 s = farResult.SampleLevel(pointClamp, at / layerSize, 0);
		float2 away = at - place;
		if (s.a > least && s.a < most)
			sum += float4(LensToScreenLight(s.rgb / s.a), 1) * exp(-1.5 * dot(away, away));
	}
	return sum.a > 0 ? sum / sum.a : 0;
}

/// Blur radius of a depth sample, taken from the background layer where that shows about the same: the layer holds means that stand
/// still, a single sample flips between a leaf and the sky behind it.
float LensSteadied(float c, float layer, float maxPx)
{
	return lerp(c, layer, smoothstep(0.5, 0.7, c / max(layer, 1e-5)) * smoothstep(2, 1.5, c / max(layer, 1e-5)) * smoothstep(2.6, 5, c * maxPx));
}

/// Blur radius in pixels in front of the focus plane up to which LensRimAt draws, under the half resolution foreground.
static const float LENS_NEAR_ENDS = 3;

/// Outline of a sharp or slightly blurred surface in front of a much more blurred background.
struct LensRim
{
	/// Light of the surface alone as screen light, already multiplied by its share.
	float3 surface;
	/// Share of the surface in the pixel after its own blur.
	float share;
	/// How much of the pixel is decided by the outline at all.
	float amount;
	/// Largest blur radius around, as a fraction of LENS_MAX_COC.
	float farthest;
	/// Blurred background behind it as screen light.
	float3 blurred;
	/// Range of the light around as screen light, which the mix must not leave.
	float3 darkest;
	float3 brightest;
};

/// Square root of the light of one of the 25 pixels around uv, row by row. Read again wherever it is needed: an array of them would leave
/// the registers, and that slows down every pixel of the pass, also while playing.
float3 LensRimColour(Texture2D<float4> sceneTex, SamplerState pointClamp, float2 uv, int i, LensFrame F)
{
	float2 offset = int2(i % 5, i / 5) - 2;
	return sqrt(LensFromDisplay(sceneTex.SampleLevel(pointClamp, uv + offset / F.size, 0).rgb));
}

/// Blur radius of one of these pixels, read again for the same reason. layer is the one of the background layer.
float LensRimRadius(Texture2D<float4> depthTex, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, int i, float layer, LensParams L, LensFrame F)
{
	float depth = depthTex.SampleLevel(pointClamp, uv + (int2(i % 5, i / 5) - 2) / F.size + depthOffset, 0).x;
	return LensSteadied(LensCoc(depth * depthScale, uv, L, F), layer, LENS_MAX_COC * F.size.y);
}

/// How far one of the 25 pixels around, with the blur radius c, belongs to the surface in front (x) and to what lies behind it (y).
/// farthest is the largest blur radius around, apartBy how clearly the two are apart, scale the pixels per blur radius.
float2 LensRimSides(float c, float farthest, float apartBy, float scale)
{
	float isBehind = smoothstep(0.5, 0.7, c / max(farthest, 1e-5)) * apartBy;
	return float2((c < 0 ? smoothstep(LENS_NEAR_ENDS, 2.6, -c * scale) : smoothstep(2.6, 1.8, c * scale)) * (1 - isBehind), isBehind);
}

/// Weight of a pixel behind the surface: the further from the middle, the less light of the surface is mixed into it.
float LensRimBeside(int i, float isBehind)
{
	float2 offset = int2(i % 5, i / 5) - 2;
	float d = dot(offset, offset);
	return isBehind * max(d * d, 0.01);
}

/// How fast the weight of a pixel falls with its squared distance for a surface with this blur radius in pixels.
float LensRimNarrow(float radius)
{
	return 2 / pow(max(radius, 0.35), 2);
}

/// Blur radius in pixels below which the pixels next to one are all that count: what lies two away has less than a ten-thousandth of the weight.
static const float LENS_RIM_SMALL = 0.9;

/// A surface without anything further away around it, blurred by its own radius: LensRimAt does nothing else there, only slower. The pixels
/// in near, one bit each, are too close to belong to it. Negative where none is left. darkest and brightest are the range of the pixels that count.
float3 LensRimAlone(Texture2D<float4> sceneTex, SamplerState pointClamp, float2 uv, float radius, uint near, out float3 darkest, out float3 brightest, LensFrame F)
{
	darkest = 10;
	brightest = 0;
	float narrow = LensRimNarrow(radius);
	float4 sum = 0;
	int reach = radius < LENS_RIM_SMALL ? 1 : 2;
	[loop] for (int row = 2 - reach; row <= 2 + reach; row++)
	{
		float3 display[5];
		int i;
		[unroll] for (i = 1; i < 4; i++)
			display[i] = sceneTex.SampleLevel(pointClamp, uv + (int2(i, row) - 2) / F.size, 0).rgb;
		display[0] = display[4] = 0;
		[branch] if (reach > 1)
		{
			display[0] = sceneTex.SampleLevel(pointClamp, uv + float2(-2, row - 2) / F.size, 0).rgb;
			display[4] = sceneTex.SampleLevel(pointClamp, uv + float2(2, row - 2) / F.size, 0).rgb;
		}
		[unroll] for (i = 0; i < 5; i++)
		{
			float2 offset = int2(i, row) - 2;
			float w = near >> (5 * row + i) & 1 || abs(offset.x) > reach ? 0 : exp(-dot(offset, offset) * narrow);
			float3 light = pow(saturate(display[i]), 2.2);
			sum += float4(light, 1) * w;
			darkest = w > 0.05 ? min(darkest, light) : darkest;
			brightest = w > 0.05 ? max(brightest, light) : brightest;
		}
	}
	return sum.a > 0 ? sum.rgb / sum.a : -1;
}

/// The colours on both sides of an outline as LensRimColour gives them, the blurred background and how clearly the two sides differ. The first
/// tap of a pixel that meets the outline finds them, and the others use them as well where they lie close by.
struct LensRimSplit
{
	bool isKnown;
	float3 behind;
	float3 surface;
	float3 blurred;
	float isClear;
};

/// Everything blurred by less than about two and a half pixels is drawn here. Splits the pixels at the outline of a surface into
/// surface and background and blurs the surface by its own radius. The depth
/// of a pixel moves with the antialiasing and says nothing certain, so the colour decides and the depth around only limits it.
/// blurred is the half resolution background, which helps where hardly any background is visible. even is the blur radius in pixels where all of the
/// surroundings are about as blurred, otherwise 1000. range is the least and the largest blur radius around.
LensRim LensRimAt(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, float4 blurred, float even, float2 range, inout LensRimSplit split, Texture2D<float4> farResult, float2 layerSize, LensParams L, LensFrame F)
{
	LensRim O = (LensRim)0;
	float maxPx = LENS_MAX_COC * F.size.y;
	[branch] if (even < 1000)
	{
		O.amount = max(LensRimSides(range.x, 0, 0, maxPx).x, LensRimSides(range.y, 0, 0, maxPx).x);
		O.share = 1;
		O.surface = O.blurred = LensRimAlone(sceneTex, pointClamp, uv, abs(even), 0, O.darkest, O.brightest, F);
		return O;
	}
	float2 depthSize;
	depthTex.GetDimensions(depthSize.x, depthSize.y);
	float finer = depthSize.y / F.size.y;
	float strongest = 0, covered = 0, total = 0, radius = 0;
	uint mask = 0, near = 0;
	int i;
	O.farthest = max(range.y, 0);
	float apartBy = smoothstep(0.8, 2, (O.farthest - (range.x > 0 ? range.x : max(-range.y, 0))) * maxPx);
	float4 behind = 0, surface = 0, front = 0;
	bool isApart = apartBy > 0 && O.farthest > 0;
	[loop] for (i = 0; i < 25; i++)
	{
		float2 offset = int2(i % 5, i / 5) - 2;
		float w = exp(-0.7 * dot(offset, offset) * finer * finer);
		float c = LensRimRadius(depthTex, pointClamp, depthScale, depthOffset, uv, i, blurred.a, L, F);
		float2 sides = LensRimSides(c, O.farthest, apartBy, maxPx);
		float isFront = sides.x, isBehind = sides.y;
		strongest = max(strongest, isFront);
		covered += w * isFront;
		radius += w * isFront * abs(c) * maxPx;
		total += w * (isFront + isBehind);
		near |= c * maxPx < -LENS_NEAR_ENDS ? 1u << i : 0;
		mask |= isFront > 0.1 ? 1u << i : 0;
		behind.a += LensRimBeside(i, isBehind);
		[branch] if (isApart && !split.isKnown)
		{
			float3 color = LensRimColour(sceneTex, pointClamp, uv, i, F);
			behind.rgb += color * LensRimBeside(i, isBehind);
			front += float4(color, 1) * isFront;
		}
	}
	if (covered <= 0)
		return O;
	O.amount = strongest;
	[branch] if (behind.a <= 0)
	{
		O.surface = O.blurred = LensRimAlone(sceneTex, pointClamp, uv, radius / covered, near, O.darkest, O.brightest, F);
		O.share = 1;
		O.amount = O.surface.r < 0 ? 0 : strongest;
		[branch] if (any(O.surface < O.darkest) || any(O.surface > O.brightest))
		{
			float4 between = LensLayerBetween(farResult, pointClamp, uv, layerSize, 0.5 * O.farthest, 2);
			O.blurred = between.a > 0 ? between.rgb : LensToScreenLight(blurred.rgb / max(blurred.a, 1e-6));
		}
		return O;
	}
	uint nearby = mask | (mask << 1 & 0x1ef7bdeu) | (mask >> 1 & 0xf7bdefu);
	nearby |= nearby << 5 | nearby >> 5;
	[branch] if (!split.isKnown)
	{
		behind.rgb /= max(behind.a, 1e-5);
		front.rgb /= front.a;
		float4 clean = LensLayerBetween(farResult, pointClamp, uv, layerSize, 0.5 * O.farthest, 2);
		O.blurred = clean.a > 0 ? clean.rgb : LensToScreenLight(blurred.rgb / max(blurred.a, 1e-6));
		float3 likely = clean.a > 0 || blurred.a > 0.25 * LENS_IN_FOCUS ? sqrt(max(LensFromScreenLight(O.blurred), 0)) : behind.rgb;
		float3 unlike = likely - front.rgb;
		float4 pure = float4(likely, 1) * 20 * dot(unlike, unlike) * smoothstep(0, 1, behind.a);
		pure += float4(behind.rgb, 1) * 1e-3;
		[loop] for (i = 0; i < 25; i++)
		{
			float3 color = LensRimColour(sceneTex, pointClamp, uv, i, F);
			unlike = color - front.rgb;
			pure += float4(color, 1) * LensRimBeside(i, LensRimSides(LensRimRadius(depthTex, pointClamp, depthScale, depthOffset, uv, i, blurred.a, L, F), O.farthest, apartBy, maxPx).y) * dot(unlike, unlike);
		}
		behind.rgb = pure.rgb / pure.a;
		[loop] for (i = 0; i < 25; i++)
		{
			float3 color = LensRimColour(sceneTex, pointClamp, uv, i, F);
			float3 apart = color - behind.rgb;
			surface += float4(color, 1) * LensRimSides(LensRimRadius(depthTex, pointClamp, depthScale, depthOffset, uv, i, blurred.a, L, F), O.farthest, apartBy, maxPx).x * (dot(apart, apart) + 1e-4);
		}
		surface.rgb /= surface.a;
		float3 across = surface.rgb - behind.rgb;
		float howApart = max(dot(across, across), 1e-4);
		float uneven = 0;
		[loop] for (i = 0; i < 25; i++)
		{
			float along = dot(LensRimColour(sceneTex, pointClamp, uv, i, F) - behind.rgb, across) / howApart;
			along = nearby >> i & 1 ? min(along, 0) : along;
			uneven += along * along * LensRimBeside(i, LensRimSides(LensRimRadius(depthTex, pointClamp, depthScale, depthOffset, uv, i, blurred.a, L, F), O.farthest, apartBy, maxPx).y);
		}
		split.isClear = smoothstep(0.004, 0.04, howApart) * smoothstep(0.4, 0.2, sqrt(uneven / max(behind.a, 1e-5)));
		split.isKnown = true;
		split.behind = behind.rgb;
		split.surface = surface.rgb;
		split.blurred = O.blurred;
	}
	behind.rgb = split.behind;
	surface.rgb = split.surface;
	O.blurred = split.blurred;
	float isClear = split.isClear;
	radius /= covered;
	covered /= total;
	float3 span = surface.rgb - behind.rgb;
	float apartness = max(dot(span, span), 1e-4);
	uint inside = mask & (mask << 1 | 0x108421u) & (mask >> 1 | 0x1084210u);
	inside &= (inside << 5 | 0x1fu) & (inside >> 5 | 0x1f00000u);
	float3 surfaceLight = LensToScreenLight(surface.rgb * surface.rgb), behindLight = LensToScreenLight(behind.rgb * behind.rgb);
	float narrow = LensRimNarrow(radius);
	float weight = 0;
	O.darkest = 10;
	[loop] for (i = 0; i < 25; i++)
	{
		float2 offset = int2(i % 5, i / 5) - 2;
		float w = near >> i & 1 ? 0 : exp(-dot(offset, offset) * narrow);
		float3 color = LensRimColour(sceneTex, pointClamp, uv, i, F);
		float along = dot(color - behind.rgb, span) / apartness;
		float share = saturate(along);
		if (i == 12)
			share = clamp(share, smoothstep(0.88, 0.98, covered), smoothstep(0.01, 0.1, covered));
		else
			share = inside >> i & 1 ? 1 : nearby >> i & 1 ? share : 0;
		float own = LensRimSides(LensRimRadius(depthTex, pointClamp, depthScale, depthOffset, uv, i, blurred.a, L, F), O.farthest, apartBy, maxPx).x;
		float guess = i == 12 ? smoothstep(0.15, 0.85, lerp(saturate(1.25 * covered - 0.125), own, 0.5)) : own;
		float3 aside = color - lerp(behind.rgb, surface.rgb, along);
		float isMix = smoothstep(0.6, 0.3, sqrt(dot(aside, aside) / apartness));
		share = lerp(guess, share, max(isClear * isMix, smoothstep(0, -0.3, along)));
		float3 light = LensToScreenLight(color * color);
		float3 rest = light - lerp(behindLight, surfaceLight, share);
		O.surface += w * (surfaceLight * share + rest * smoothstep(0, 0.5, share));
		O.share += w * share;
		weight += w;
		O.darkest = w > 0.05 ? min(O.darkest, light) : O.darkest;
		O.brightest = w > 0.05 ? max(O.brightest, light) : O.brightest;
	}
	O.amount = weight > 0 ? strongest : 0;
	O.surface /= max(weight, 1e-20);
	O.share /= max(weight, 1e-20);
	return O;
}

/// Blur radius in pixels in front of the focus plane at which the half resolution foreground has taken over.
static const float LENS_DETAIL_ENDS = 3;

/// Fine detail that the foreground layer has lost to its resolution alone. A surface that comes out of the focus plane gets
/// it back, less and less, so no step shows inside the surface. Nothing is added where something closer covers it.
float3 LensLostDetail(Texture2D<float4> sceneTex, SamplerState linearClamp, float3 sharp, float3 front, float2 uv, LensFrame F)
{
	float3 low = 0;
	[unroll] for (int i = 0; i < 9; i++)
	{
		int2 at = int2(i % 3, i / 3) - 1;
		float w = (2 - abs(at.x)) * (2 - abs(at.y)) / 16.0;
		low += w * LensToScreenLight(LensFromDisplay(sceneTex.SampleLevel(linearClamp, uv + at * 1.5 / F.size, 0).rgb));
	}
	float isCovered = saturate(6 * LensMax(abs(front - low)) - 0.6);
	return (LensToScreenLight(LensFromDisplay(sharp)) - low) * (1 - isCovered);
}

/// How far the foreground layer can be relied on at a pixel in front of the focus plane, 0 to 1. cover is what the layer
/// holds there, radius the blur of the pixel. The share of the blur disc that shows a similarly blurred foreground tells the least a
/// complete layer covers: half inside a surface, a twentieth at its outline, next to nothing on a stalk.
float LensNearTrust(Texture2D<float4> depthTex, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, float cover, float radius, LensParams L, LensFrame F)
{
	if (cover <= 0 || cover >= 0.95)
		return cover > 0 ? 1 : 0;
	const int taps = 16;
	float2 toUv = float2(1 / L.squeeze, 1) * radius * LENS_MAX_COC * float2(F.size.y / F.size.x, 1);
	float expected = 0;
	float2 radial = float2(1, 0), tangent = float2(0, 1), middle = 0, extent = 1;
	[branch] if (L.astigmatism > 0)
	{
		L.frontStop = 0;
		L.clipShape = 0;
		L.edge = 0;
		LensPupilShape S = LensPupilFor(radius, radius, -1, LensPhotoPupilAt(LensField(uv, F), L, F, true));
		radial = S.radial;
		tangent = S.tangent;
		middle = S.middle;
		extent = S.extent;
	}
	[loop] for (int i = 0; i < taps; i++)
	{
		float2 p = middle + LensTap(i, taps) * extent;
		float2 at = uv + (radial * p.x + tangent * p.y) * toUv;
		float c = LensCoc(depthTex.SampleLevel(pointClamp, at + depthOffset, 0).x * depthScale, at, L, F);
		expected += c < -0.3 * radius ? 1.0 / taps : 0;
	}
	return smoothstep(0.6, 1, cover / (0.015 + 0.5 * pow(expected, 4)));
}

/// Reach of the halation of film in picture heights.
static const float LENS_FILM_REACH = 0.022;
/// Light it adds beside a clipped highlight with the slider at 100. It grows with the square of the slider.
static const float LENS_FILM_AMOUNT = 0.22;
static const float3 LENS_FILM_RED = float3(1, 0.2, 0.035);
/// Light of a place from which the halation starts to fade there, and at which none is left: a bright sky stays neutral.
static const float2 LENS_FILM_SHADE = float2(0.25, 0.6);

/// How strongly light passes through the film to its back, 0 below a surface in the shade and 1 for a clipped highlight.
float LensFilmExposure(float3 light)
{
	return smoothstep(0.3, 2.2, 0.5 * LensLuma(light) + 0.5 * LensMax(light));
}

/// Distance in layer texels between the reads of LensFilmLight. Both passes that share it must get the same number.
int LensFilmStep(float layerHeight)
{
	return clamp((int)round(0.25 * LENS_FILM_REACH * layerHeight), 1, 6);
}

/// Whether LensFilmLight reads a texel. Nobody needs the light of the others.
bool LensFilmIsRead(int2 texel, int2 layerSize)
{
	int step_ = LensFilmStep(layerSize.y);
	return (texel.x % step_ == 0 || texel.x == layerSize.x - 1) && (texel.y % step_ == 0 || texel.y == layerSize.y - 1);
}

/// Strongest light for the warm rim of the glass that a texel can carry.
static const float LENS_FILM_RIM_MOST = 9;

/// Light around a texel of the finished layers with a tent as wide as the step: x as exposure of the film, y as light for the warm rim of
/// the glass. Read at every step it counts every texel alike, so a point of light leaves no pattern and does not flicker when it moves.
float2 LensFilmAround(Texture2D<float4> nearTex, Texture2D<float4> farTex, int2 texel, int2 layerSize)
{
	int reach = LensFilmStep(layerSize.y) - 1;
	float2 sum = 0;
	[loop] for (int y = -reach; y <= reach; y++)
		[loop] for (int x = -reach; x <= reach; x++)
		{
			int2 at = clamp(texel + int2(x, y), 0, layerSize - 1);
			float4 behind = farTex.Load(int3(at, 0));
			float4 front = nearTex.Load(int3(at.x, max(at.y, LENS_LAMP_ROWS), 0));
			float3 light = LensFromScreenLight(LensToScreenLight(behind.rgb / max(behind.a, 1e-5)) * saturate(1 - front.a) + max(front.rgb, 0));
			sum += (reach + 1 - abs(x)) * (reach + 1 - abs(y)) * float2(LensFilmExposure(light), LensLampLight(min(light, 10), LENS_GLOW_RIM_CUTOFF));
		}
	return sum / ((reach + 1) * (reach + 1) * (reach + 1) * (reach + 1));
}

/// The last bits of the four numbers of a far layer texel carry 7 bits of film exposure and 6 of rim light.
static const uint4 LENS_FILM_BITS = uint4(8, 8, 8, 16);

/// Nearest 16 bit numbers that end with the given bits.
uint4 LensWithLastBits(float4 value, uint4 last)
{
	uint4 bits = f32tof16(clamp(value, 0, 65000));
	return ((max(bits + LENS_FILM_BITS / 2, last) - last) & ~(LENS_FILM_BITS - 1)) + last;
}

/// Hides the light of LensFilmAround in a texel of the far layer. Its colour changes by less than 0.4 percent, its blur by less than 0.8.
float4 LensFilmStore(float4 layer, float2 light)
{
	uint2 codes = (uint2)round(float2(127, 63) * sqrt(saturate(light / float2(1, LENS_FILM_RIM_MOST))));
	uint code = codes.x | codes.y << 7;
	uint4 last = uint4(code, code >> 3, code >> 6, code >> 9) & (LENS_FILM_BITS - 1);
	float a = f16tof32(LensWithLastBits(layer, last).a);
	return f16tof32(LensWithLastBits(float4(layer.rgb * (a / max(layer.a, 1e-6)), a), last));
}

float2 LensFilmStored(float4 layer)
{
	uint4 last = f32tof16(layer) & (LENS_FILM_BITS - 1);
	uint code = last.r | last.g << 3 | last.b << 6 | last.a << 9;
	float2 light = float2(code & 127, code >> 7) / float2(127, 63);
	return light * light * float2(1, LENS_FILM_RIM_MOST);
}

/// Light that spreads to a place of the picture inside the film (x) and as the warm rim of the glass (y). 0 with the halation off and
/// without the foreground layer, where nobody can tell what covers the light. farResult must carry what LensFilmStore left there. Every pixel of a block reads a quarter of the
/// rows: the light is far softer than a block.
float2 LensFilmLight(Texture2D<float4> nearResult, bool hasNear, Texture2D<float4> farResult, float2 uv, int2 pixel, LensParams L)
{
	[branch] if (!hasNear || L.flare.halation <= 0 || nearResult.Load(int3(LENS_LAMPS, 0, 0)).x <= 0)
		return 0;
	float2 layerSize;
	farResult.GetDimensions(layerSize.x, layerSize.y);
	int step_ = LensFilmStep(layerSize.y);
	float2 place = (uv * layerSize - 0.5) / step_;
	float reach = LENS_FILM_REACH * layerSize.y / step_;
	int2 last = (int2)layerSize - 1;
	float2 side = 1 - 2 * (pixel & 1);
	place = 0.25 * LensQuadSum(float4(place, 0, 0), side).xy;
	float2 sum = 0, weight = 0;
	[loop] for (int y = (int)ceil(place.y - reach) + (pixel.x & 1) + 2 * (pixel.y & 1); y <= place.y + reach; y += 4)
	{
		float away = y - place.y;
		float span = sqrt(max(reach * reach - away * away, 0));
		[loop] for (int start = (int)ceil(place.x - span); start <= place.x + span; start += 5)
		{
			float4 stored[5];
			int i;
			[unroll] for (i = 0; i < 5; i++)
				stored[i] = farResult.Load(int3(clamp(int2(start + i, y) * step_, 0, last), 0));
			[unroll] for (i = 0; i < 5; i++)
			{
				int x = start + i;
				float2 r2 = ((x - place.x) * (x - place.x) + away * away) / (reach * reach) * float2(1, LENS_FILM_REACH * LENS_FILM_REACH / (LENS_GLOW_RIM * LENS_GLOW_RIM));
				float2 w = x <= place.x + span ? saturate(1 - r2) / (1 + float2(5, 6) * r2) : 0;
				sum += w * LensFilmStored(stored[i]);
				weight += w;
			}
		}
	}
	float4 all_ = LensQuadSum(float4(sum, weight), side);
	return all_.xy / max(all_.zw, 1e-4);
}

/// Glow of the glass at a place of the picture, as light to add: lifts the shadows around a lamp and draws a warm rim along
/// the edge of strong light. rim is the second value of LensFilmLight.
float3 LensGlow(Texture2D<float4> nearResult, SamplerState linearClamp, float2 uv, float2 layerSize, float rim, LensParams L)
{
	LensGlowGrid G = LensGlowGridOf(layerSize);
	float2 p = uv * G.cells - 0.5;
	float2 f = frac(p);
	int2 base = (int2)floor(p);
	float2 a = (1 - f) * (1 - f) * (1 - f) / 6, d = f * f * f / 6;
	float2 b = 2.0 / 3 - f * f * (1 - 0.5 * f), c = 1 - a - b - d;
	float4 rows = float4(a.y, b.y, c.y, d.y);
	float left = clamp(base.x - 1 + b.x / (a.x + b.x), 0, G.cells.x - 1);
	float right = clamp(base.x + 1 + d.x / (c.x + d.x), 0, G.cells.x - 1);
	float4 wide = 0;
	[unroll] for (int j = 0; j < 4; j++)
	{
		float2 start = LensGlowTexel(int2(0, clamp(base.y - 1 + j, 0, G.cells.y - 1)), G) + 0.5;
		wide += rows[j] * ((a.x + b.x) * nearResult.SampleLevel(linearClamp, (start + float2(left, 0)) / layerSize, 0)
			+ (c.x + d.x) * nearResult.SampleLevel(linearClamp, (start + float2(right, 0)) / layerSize, 0));
	}
	float3 glow = LENS_GLOW_SHARE.x * float3(1, 0.86, 0.7) * wide.rgb;
	glow += LENS_GLOW_SHARE.y * wide.a * rim * float3(1, 0.62, 0.36) * wide.rgb / max(LensMax(wide.rgb), 1e-5);
	return L.glow * lerp(1, float3(1.1, 0.72, 0.48), 0.8 * saturate(L.flare.halation - 1)) * glow;
}

/// Glow of the glass at a place of the picture, as light to add before the picture is finished.
float3 LensStrayLight(Texture2D<float4> nearResult, bool hasNear, Texture2D<float4> farResult, SamplerState linearClamp, float2 uv, float rim, LensParams L)
{
	float2 layerSize;
	farResult.GetDimensions(layerSize.x, layerSize.y);
	[branch] if (hasNear && L.glow > 0)
		return LensGlow(nearResult, linearClamp, uv, layerSize, rim, L);
	return 0;
}

/// The finished light of a place with the glow on it. A bright place only gets brighter, so the warm glow does not tint the sky.
float3 LensWithGlow(float3 light, float3 glow)
{
	float top = LensMax(light);
	return light + lerp(glow, light * (LensMax(glow) / max(top, 1e-3)), smoothstep(LENS_FILM_SHADE.x, LENS_FILM_SHADE.y, 0.5 * LensLuma(light) + 0.5 * top));
}

/// Halation of film, as light to add to the finished light own: what is bright bleeds red over its edge into darker surroundings. The
/// bright side itself keeps its colour. spread is the first value of LensFilmLight.
float3 LensFilmHalation(float spread, float3 own, LensParams L)
{
	float slider = L.flare.halation;
	float shade = 1 - smoothstep(LENS_FILM_SHADE.x, LENS_FILM_SHADE.y, 0.5 * LensLuma(own) + 0.5 * LensMax(own));
	return shade * LENS_FILM_AMOUNT * slider * slider * LENS_FILM_RED * max(spread - LensFilmExposure(own), 0);
}

/// What shows through a blurred flame. It was continued there from both sides, so it is softened until the two sides meet without a line.
float4 LensBehindFlame(Texture2D<float4> farResult, SamplerState linearClamp, float2 uv, float4 behind, float inFlame, LensFrame F)
{
	const int taps = 24;
	float4 sum = 0;
	[loop] for (int i = 0; i < taps; i++)
	{
		float4 s = farResult.SampleLevel(linearClamp, uv + LensTap(i, taps) * 0.025 * smoothstep(0.1, 1, inFlame) * float2(F.size.y / F.size.x, 1), 0);
		if (s.a > 0.25 * LENS_IN_FOCUS)
			sum += float4(s.rgb / s.a, 1);
	}
	return sum.a > 0 ? float4(sum.rgb / sum.a, 1) * max(behind.a, LENS_IN_FOCUS) : behind;
}

/// How far LensChannelLight stretches the highlights; closer to 1 gives stronger colour next to white.
static const float LENS_CHANNEL_HEADROOM = 1.4;

/// Light of every channel on its own. When the channels come from different places, the brightest one must not scale the
/// others: that turns the finest grain of a bright sky into coloured speckles.
float3 LensChannelLight(float3 c)
{
	c = pow(saturate(c), 2.2);
	return c / (LENS_CHANNEL_HEADROOM - c);
}

/// Inverse of LensChannelLight.
float3 LensChannelDisplay(float3 c)
{
	return pow(saturate(c * LENS_CHANNEL_HEADROOM / (1 + c)), 1 / 2.2);
}

/// The sharp picture for one tap, averaged up to the neighbouring taps, so the steps between them do not show.
float3 LensAberrationSharp(Texture2D<float4> sceneTex, SamplerState linearClamp, float2 uv, float2 shift, int count, float edgeSoft, LensFrame F)
{
	float2 f = LensField(uv, F);
	float2 along = shift * 6 / (count + 1);
	float reach = length(along);
	float2 axis = reach > 1e-6 ? along / reach : float2(1, 0);
	float soft = 0.0045 * edgeSoft * smoothstep(0.12, 1, LensSpread(f));
	float2 extent = float2(max(reach, soft), soft);
	[branch] if (extent.x * F.size.y < 0.25)
		return LensCatmullRom(sceneTex, linearClamp, uv, F.size);
	float3 sum = 0;
	[unroll] for (int i = 0; i < 4; i++)
	{
		float2 p = float2(i - 1.5, (i * 2 % 4 + i / 2) - 1.5) * 0.25 * extent;
		sum += LensChannelLight(sceneTex.SampleLevel(linearClamp, LensFieldToUv(f + axis * p.x + float2(-axis.y, axis.x) * p.y, F), 0).rgb);
	}
	return LensChannelDisplay(sum / 4);
}

/// How much of a blurred flame lies over a pixel, for LensComposite. Searched only where the foreground layer holds something, or where there is none.
float LensFlameOver(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, Texture2D<float4> nearResult, bool hasNear, SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, LensParams L, LensFrame F)
{
	float2 layerSize;
	nearResult.GetDimensions(layerSize.x, layerSize.y);
	bool hasLayer = hasNear && nearResult.Load(int3(LENS_LAMPS, 0, 0)).x > 0;
	[branch] if (hasLayer && nearResult.SampleLevel(linearClamp, LensNearUv(uv, layerSize.y), 0).a <= 1e-3)
		return 0;
	return LensFlame(sceneTex, depthTex, linearClamp, pointClamp, depthScale, depthOffset, uv, L, F).y;
}

/// How LensAberrationSharp shall read the sharp picture of a tap. With count 0 the caller has it already.
struct LensSharpTap
{
	float2 shift;
	int count;
	float edgeSoft;
};

/// Step 4, full resolution: sharp image, background blur, then foreground blur and the glow of the glass on top. A pixel in front of the
/// focus plane gives way to the background only as far as the foreground layer covers it, otherwise it stays sharp. Where a very
/// wide blur leaves no background to be found, the foreground itself fills the gap. held is what LensSharpFlame finds here.
float3 LensComposite(float3 sharp, Texture2D<float4> sceneTex, Texture2D<float4> depthTex, Texture2D<float4> nearResult, bool hasNear, Texture2D<float4> farResult,
	SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, float3 flares, float2 held, float inFlame, LensSharpTap glass, inout LensRimSplit split, LensParams L, LensFrame F)
{
	float2 layerSize, depthSize;
	farResult.GetDimensions(layerSize.x, layerSize.y);
	depthTex.GetDimensions(depthSize.x, depthSize.y);
	float maxPx = LENS_MAX_COC * F.size.y;

	float2 p = (uv + depthOffset) * depthSize - 0.5;
	float2 f = saturate(p - floor(p));
	float4 behind = LensBicubic(farResult, linearClamp, uv, layerSize);
	float replaced = 0, inFront = 0, blur = 0, nearest = 1;
	float4 block[4];
	int i;
	[unroll] for (i = 0; i < 4; i++)
		block[i] = depthTex.Gather(pointClamp, (floor(p) + 2 * int2(i % 2, i / 2)) / depthSize) * depthScale;
	float4 middle = float4(block[0].y, block[1].x, block[2].z, block[3].w);
	float4 closest = float4(min(min(block[0].x, block[0].z), min(middle.y, middle.z)), min(min(block[1].w, block[1].y), min(middle.x, middle.w)),
		min(min(block[2].w, block[2].y), min(middle.x, middle.w)), min(min(block[3].z, block[3].x), min(middle.y, middle.z)));
	closest = depthSize.y >= 0.5 * F.size.y ? min(middle, closest) : middle;
	[unroll] for (i = 0; i < 4; i++)
	{
		int2 corner = int2(i % 2, i / 2);
		float2 w = corner ? f : 1 - f;
		if (w.x * w.y < 0.01)
			continue;
		float2 at = (floor(p) + corner + 0.5) / depthSize - depthOffset;
		float around = LensCoc(closest[i], at, L, F);
		float c = LensSteadied(around * maxPx < -2 ? around : LensCoc(middle[i], at, L, F), behind.a, maxPx);
		blur += w.x * w.y * c;
		nearest = min(nearest, c);
		float share = w.x * w.y * smoothstep(0.5, 2, abs(c) * maxPx);
		replaced += share;
		inFront += c < 0 ? share : 0;
	}

	float4 over = 0;
	if (hasNear)
		over = LensBicubic(nearResult, linearClamp, LensNearUv(uv, layerSize.y) + float2(0, uv.y * layerSize.y < 4 ? 1 / layerSize.y : 0), layerSize);
	bool hasLayer = hasNear && nearResult.Load(int3(LENS_LAMPS, 0, 0)).x > 0;
	if (over.a > 1e-3 || !hasLayer)
	{
		replaced = hasLayer ? max(replaced, saturate(6 * inFlame)) : replaced * (1 - saturate(6 * inFlame));
	}
	else
		inFlame = 0;
	bool isRim = false, isEven = false;
	float2 range = 0;
	[branch] if (!F.isMoving)
	{
		float2 depths = float2(1e9, 0);
		[unroll] for (int j = 0; j < 8; j++)
		{
			int2 side = int2(j % 2, j / 2 % 2) * 2 - 1;
			float2 at = (floor((uv + depthOffset) * depthSize) + 0.5 + (j < 4 ? 1.5 * side : j < 6 ? float2(side.x, 0) : float2(0, side.x))) / depthSize;
			float4 four = j < 4 ? depthTex.Gather(pointClamp, at) : depthTex.SampleLevel(pointClamp, at, 0).xxxx;
			depths = float2(min(depths.x, min(min(four.x, four.y), min(four.z, four.w))), max(depths.y, max(max(four.x, four.y), max(four.z, four.w))));
		}
		float closest = min(LensSteadied(LensCoc(depths.x * depthScale, uv, L, F), behind.a, maxPx), blur) * maxPx;
		float farthest = max(LensSteadied(LensCoc(depths.y * depthScale, uv, L, F), behind.a, maxPx), blur) * maxPx;
		isRim = closest < 2.6 && farthest > -LENS_NEAR_ENDS && max(farthest, -closest) > 0.4;
		range = float2(closest, farthest) / maxPx;
		isEven = farthest - closest < 0.8 && closest > -LENS_NEAR_ENDS;
	}
	[branch] if (replaced > 0.985 && !isRim && over.a <= 1e-3 && behind.a > 0.25 * LENS_IN_FOCUS && inFlame <= 0 && all(held <= 0) && inFront <= 0)
		return LensToDisplay(LensWithGlow(behind.rgb / behind.a, flares));
	[branch] if (glass.count > 0)
		sharp = LensAberrationSharp(sceneTex, linearClamp, uv, glass.shift, glass.count, glass.edgeSoft, F);
	float kept = inFlame > 0 ? 0 : LensHeld(held, sharp);
	replaced *= 1 - kept;
	if (replaced <= 0 && !isRim && all(over <= 0) && all(flares <= 0))
		return sharp;

	float3 color = LensToScreenLight(LensFromDisplay(sharp));
	if (replaced > 0 || isRim)
	{
		[branch] if (inFlame > 0 && hasLayer)
			behind = LensBehindFlame(farResult, linearClamp, uv, behind, inFlame, F);
		float3 blurred = LensToScreenLight(behind.rgb / max(behind.a, 1e-6));
		if (behind.a > 0.25 * LENS_IN_FOCUS)
		{
			[branch] if (inFront > 0)
				replaced -= inFront * (1 - LensNearTrust(depthTex, pointClamp, depthScale, depthOffset, uv, over.a, max(-blur, 0), L, F));
			color = lerp(color, blurred, replaced);
		}
		else if (over.a > 0.25)
			color = lerp(color, max(over.rgb, 0) / over.a, inFront * smoothstep(0.25, 0.75, over.a));
		float outline = smoothstep(-LENS_NEAR_ENDS, -2.6, blur * maxPx) * (1 - kept);
		[branch] if (isRim && outline > 0)
		{
			LensRim rim = LensRimAt(sceneTex, depthTex, pointClamp, depthScale, depthOffset, uv, behind, isEven ? blur * maxPx : 1000, range, split, farResult, layerSize, L, F);
			float3 drawn = clamp(rim.blurred * (1 - rim.share) + rim.surface, min(rim.darkest, rim.blurred), max(rim.brightest, rim.blurred));
			float outlined = rim.amount * outline * lerp(smoothstep(3, 8, behind.a / LENS_IN_FOCUS), 1, rim.share);
			color = lerp(color, drawn, outlined);
		}
	}
	if (over.a > 1e-3)
	{
		float3 front = max(over.rgb, 0) / over.a;
		float leaves = -nearest * maxPx;
		[branch] if (blur * maxPx < -0.3 && leaves < LENS_DETAIL_ENDS && !F.isMoving)
		{
			float3 own = LensToScreenLight(LensFromDisplay(sharp));
			float3 detailed = front + LensLostDetail(sceneTex, linearClamp, sharp, front, uv, F) * smoothstep(LENS_DETAIL_ENDS, 0.5, leaves);
			front = clamp(detailed, min(front, own), max(front, own));
		}
		color = lerp(color, front, saturate(over.a * 1.006));
	}
	return LensToDisplay(LensWithGlow(LensFromScreenLight(color), flares));
}

/// Everything a depth of field step can learn from the engine constants.
struct LensSetup
{
	LensParams lens;
	LensFrame frame;
};

LensSetup LensMakeSetup(LensPhoto P, float2 size, float focusDistance)
{
	LensSetup O;
	O.lens = P.lens;
	O.frame = LensMakeFrame(size, focusDistance, P.blurStrength, P.isMoving, P.isGame);
	O.frame.tone = P.tone;
	O.frame.isScene = P.isScene;
	return O;
}

/// How much further the falloff can grow outside of the image circle.
static const float LENS_CIRCLE_BEYOND = 0.1;

/// Light left at a place of the picture. On a frame wider than 16:9 the falloff is spread over part of the extra width, so
/// the sides do not go black, and it keeps growing up to the very edge.
float LensVignette(float2 field, LensScreen S, LensFrame F)
{
	float2 place = field * float2(sqrt(min(1.7778 * F.size.y / F.size.x, 1)), 1);
	float r2 = dot(place, place);
	if (S.imageCircle > 0 && r2 > S.imageCircle)
		r2 = S.imageCircle + LENS_CIRCLE_BEYOND * (1 - exp((S.imageCircle - r2) / LENS_CIRCLE_BEYOND));
	float falloff = 1 + 0.9 * S.vignette * r2;
	float mechanical = 1 - 0.55 * S.vignette * smoothstep(0.55, 1.1, sqrt(r2));
	return mechanical / (falloff * falloff);
}

/// The finished picture as the game would have drawn it with less light: back through its film curve, dimmed, and through the
/// curve again. Shadows sink to black and colours deepen instead of turning grey.
float3 LensDim(float3 display, float share)
{
	return LensEncode(saturate(LensFilm(LensUndoFilm(display) * share) / LensFilm(LENS_FILM_WHITE).x));
}

/// Noise of one step of an 8-bit picture with a triangular spread. It hides the bands that a slow falloff leaves in a clear sky.
float3 LensGrain(float2 pixel)
{
	float3 a = frac(sin(dot(pixel, float2(12.9898, 78.233)) + float3(0, 1.7, 3.1)) * 43758.5453);
	float3 b = frac(sin(dot(pixel, float2(39.3461, 11.135)) + float3(0.6, 2.3, 4.7)) * 24634.6345);
	return (a + b - 1) / 255;
}

/// Light of the picture before the film curve of the game: colour holds the hue, gain the exposure.
struct LensGraded
{
	float3 colour;
	float gain;
};

/// Place in the window: 1 on its edge, below 1 inside. For a gradient, 1 on its middle line, in picture heights.
float LensWindowPlace(LensWindow W, float2 uv, float2 size)
{
	float2 p = (uv - W.centre) * float2(size.x / size.y, 1);
	p = float2(p.x * W.turn.x + p.y * W.turn.y, p.y * W.turn.x - p.x * W.turn.y);
	if (W.shape >= 5)
		return 1 + p.y;
	float2 q = abs(p) / W.size;
	if (W.shape <= 2)
		return length(q);
	q *= q;
	q *= q;
	q *= q;
	return pow(q.x + q.y, 0.125);
}

/// Share of the window at a place of the picture, with a curve that has no visible edges.
float LensWindowMask(LensWindow W, float2 uv, float2 size)
{
	float thinnest = 1.5 / size.y / (W.shape >= 5 ? 1 : min(W.size.x, W.size.y));
	float t = saturate(0.5 + 0.5 * (1 - LensWindowPlace(W, uv, size)) / max(W.feather, thinnest));
	float inside = t * t * t * (t * (6 * t - 15) + 10);
	return W.shape % 2 == 0 ? 1 - inside : inside;
}

/// 0 for light up to 1, a little above mid grey, and 1 for the white of the film curve.
float LensHighlight(float light)
{
	return smoothstep(0, 2.585, log2(max(light, 1e-4)));
}

/// Saturation from -1 to 1 of light with the given luma. More of it raises the distance of the channels as a power, so none is
/// emptied, and does less to colours that are strong already.
float3 LensSaturate(float3 c, float luma, float amount)
{
	if (amount <= 0)
		return luma + (c - luma) * (1 + amount);
	float highest = max(LensMax(c), 1e-6);
	float pale = pow(min(c.r, min(c.g, c.b)) / highest, 0.33);
	float3 strong = pow(c / highest, 1 + amount * pale);
	return strong * luma / max(LensLuma(strong), 1e-6);
}

/// White balance, saturation, exposure and contrast. All settings fade with the mask; bright parts take half of them.
LensGraded LensWindowGrade(LensGraded G, LensWindow W, float mask)
{
	float held = mask * (1 - 0.5 * LensHighlight(sqrt(LensMax(G.colour) * LensLuma(G.colour)) * G.gain));
	float3 balance = exp2(W.balance * held);
	float3 c = G.colour * balance / LensLuma(balance);
	float luma = LensLuma(c);
	G.colour = LensSaturate(c, luma, W.saturation * mask);
	G.gain *= exp2(W.stops * held);
	G.gain *= pow(max(luma * G.gain, 0.002) / 0.29, W.contrast * held);
	return G;
}

/// Inverse of LensUndoFilm for graded light. The middle channel keeps most of its place between the lowest and the highest, so
/// exposure does not turn the hue. Bright colours take only half of the strength that darkening adds, or a pale sky would turn
/// teal. What is brighter than white fades to white instead of clipping channel by channel.
float3 LensDoFilm(LensGraded G)
{
	float full = LensFilm(LENS_FILM_WHITE).x;
	float3 plain = LensFilm(G.colour) / full;
	float3 c = LensFilm(G.colour * G.gain) / full;
	float low = min(plain.r, min(plain.g, plain.b)), span = LensMax(plain) - low;
	float least = min(c.r, min(c.g, c.b));
	if (span > 1e-5)
		c = lerp(c, least + (LensMax(c) - least) * (plain - low) / span, 0.65);
	float highest = LensMax(c);
	float strength = (highest - least) / max(highest, 1e-5), before = span / max(LensMax(plain), 1e-5);
	if (strength > before)
		c = highest - (highest - c) * lerp(1, before / strength, 0.5 * LensHighlight(LensMax(G.colour)));
	float over = max(highest, 1);
	return LensEncode(saturate(lerp(c / over, 1, saturate((over - 1) / 0.2158))));
}

/// OKLab: x the brightness from 0 to 1, yz the colour with 0 as grey. The cube root keeps the steps of dark parts apart.
float3 LensToLab(float3 c)
{
	float3 cones = pow(max(float3(dot(c, float3(0.41222147, 0.53633254, 0.05144599)), dot(c, float3(0.2119035, 0.68069955, 0.10739696)), dot(c, float3(0.08830246, 0.28171884, 0.6299787))), 0), 1 / 3.0);
	return float3(dot(cones, float3(0.21045426, 0.79361779, -0.00407205)), dot(cones, float3(1.9779985, -2.42859221, 0.45059371)), dot(cones, float3(0.02590404, 0.78277177, -0.80867577)));
}

float3 LensFromLab(float3 lab)
{
	float3 cones = float3(lab.x + 0.39633779 * lab.y + 0.21580376 * lab.z, lab.x - 0.10556134 * lab.y - 0.06385417 * lab.z, lab.x - 0.08948418 * lab.y - 1.29148554 * lab.z);
	cones *= cones * cones;
	return float3(dot(cones, float3(4.07674166, -3.30771159, 0.23096993)), dot(cones, float3(-1.26843800, 2.60975740, -0.34131940)), dot(cones, float3(-0.00419609, -0.70341861, 1.70761470)));
}

/// How far a colour is from grey of the same luma: 1 at the end of what the screen shows.
float LensReach(float3 c, float luma)
{
	return max((LensMax(c) - luma) / max(1 - luma, 1e-5), (luma - min(c.r, min(c.g, c.b))) / max(luma, 1e-5));
}

/// LensReach that no colour look goes beyond. The last bit would lose a channel in dark warm rooms.
static const float LENS_LOOK_STRONGEST = 0.96;

/// Tint of dark parts and of bright ones. Both leave black and white alone.
float2 LensLookTint(float bright, float4 tint)
{
	return 6.75 * bright * (1 - bright) * ((1 - bright) * tint.xy + bright * tint.zw);
}

/// The finished picture in a colour look. It changes the brightness by a curve that is never flat, turns and pales the colours by a
/// matrix and tints dark and bright parts apart, weaker where a cold tint meets skin. A colour that gets stronger than
/// the screen can show is held back softly instead of losing a channel. What a brighter screen shows above white stays on top.
float3 LensColourLook(float3 display, LensLook O, float2 pixel)
{
	float3 shown = saturate(display), grain = LensGrain(pixel + 17);
	float3 c = saturate(shown + grain * saturate(255 * shown));
	c = lerp(c / 12.92, pow((c + 0.055) / 1.055, 2.4), step(0.04045, c));
	float3 lab = LensToLab(c);
	float bright = lab.x;
	float guard = LENS_LOOK_GUARD;
	float2 colour = lab.yz, tint = 0;
	[branch] if (O.profile > 0)
	{
		uint row = O.profile - 1;
		float4 tone = LENS_LOOK_TONE[row], turn = LENS_LOOK_COLOUR[row], filter = LENS_LOOK_FILTER[row];
		float light = saturate(lab.x + dot(lab.yz, filter.xy) * sqrt(saturate(lab.x)));
		light = saturate(light + tone.x * light * (1 - light) * (light - tone.y));
		float2 turned = float2(dot(lab.yz, turn.xy), dot(lab.yz, turn.zw)) * (light * tone.w / max(lab.x, 1e-3)) * (1 + filter.z * smoothstep(0.55, 1, light));
		bright = lerp(lab.x, tone.z + tone.w * light, O.strength);
		colour = lerp(lab.yz, turned, O.strength);
		tint = O.strength * tone.w * LensLookTint(light, LENS_LOOK_TINT[row]);
		guard = lerp(guard, filter.w, O.strength);
	}
	bright = saturate(bright);
	tint += abs(O.split) * LensLookTint(bright, LENS_LOOK_SPLIT[O.split > 0 ? 1 : 0]);
	float strong = length(lab.yz);
	float skin = smoothstep(0.6, 0.95, dot(lab.yz, LENS_LOOK_SKIN) / max(strong, 1e-5)) * smoothstep(0.015, 0.06, strong);
	tint *= 1 + guard * skin * min(dot(tint, LENS_LOOK_SKIN) / max(length(tint), 1e-6), 0);
	float3 graded = LensFromLab(float3(bright, colour + tint));
	float luma = saturate(LensLuma(graded));
	float before = min(LensReach(c, LensLuma(c)), 1), after = LensReach(graded, luma), room = max(LENS_LOOK_STRONGEST - before, 1e-3);
	if (after > before)
		graded = luma + (graded - luma) * (before + room * (1 - exp(-(after - before) / room))) / after;
	return LensEncode(saturate(graded)) + grain.gbr + (display - shown);
}

/// Outline while the window is being set: a line where half of the effect is left, dashes where it begins and ends, a cross in
/// the centre.
float3 LensDrawWindow(float3 display, LensWindow W, float2 uv, float2 size)
{
	float unit = size.y / 1080;
	float place = LensWindowPlace(W, uv, size);
	float2 slope = float2(LensWindowPlace(W, uv + float2(1 / size.x, 0), size), LensWindowPlace(W, uv + float2(0, 1 / size.y), size)) - place;
	float steep = max(length(slope), 1e-6);
	float2 pixel = abs(uv - W.centre) * size / unit;
	float away = abs(place - 1) / steep / unit;
	float2 across = abs(slope);
	float run = across.x > across.y ? uv.y * size.y : uv.x * size.x;
	if (frac(run / (16 * unit)) < 0.55 && W.feather > 0.02)
		away = min(away, abs(abs(place - 1) - W.feather) / steep / unit + 0.35);
	if (max(pixel.x, pixel.y) < 9)
		away = min(away, min(pixel.x, pixel.y));
	return lerp(lerp(display, 0.04, saturate(2.6 - away) * 0.4), 0.95, saturate(1.35 - away) * 0.88);
}

/// Windows whose mask is worked out even when they are off. Skipping it changes the last bit of the pictures of version 1.4.
static const int LENS_EXACT_WINDOWS = 2;

/// The finished picture with the vignette and the power windows, in one trip through the light. share is what the vignette
/// leaves. Where no window reaches, the result is that of LensDim. The colour look comes last, only the outlines keep their colour.
float3 LensWindows(float3 display, float share, float3 codes[LENS_WINDOWS], LensLook look, float2 uv, float2 size)
{
	LensWindow windows[LENS_WINDOWS];
	float masks[LENS_WINDOWS];
	float reach = 0;
	[unroll] for (int i = 0; i < LENS_WINDOWS; i++)
	{
		windows[i] = (LensWindow)0;
		masks[i] = 0;
		[branch] if (i < LENS_EXACT_WINDOWS || codes[i].x >= LENS_WINDOW_TAG)
		{
			windows[i] = LensUnpackWindow(codes[i]);
			masks[i] = windows[i].shape > 0 && !windows[i].isPlain ? LensWindowMask(windows[i], uv, size) : 0;
		}
		reach += masks[i];
	}
	float2 pixel = floor(uv * size);
	float touched = saturate(64 * reach);
	[branch] if (touched > 0)
	{
		LensGraded G;
		G.colour = LensUndoFilm(display + LensGrain(pixel + 17) * touched * saturate(255 * display)) * share;
		G.gain = 1;
		[unroll] for (int j = 0; j < LENS_WINDOWS; j++)
		{
			[branch] if (masks[j] > 0)
				G = LensWindowGrade(G, windows[j], masks[j]);
		}
		display = LensDoFilm(G);
	}
	else if (share < 1)
		display = LensDim(display, share);
	display += LensGrain(pixel) * max(touched, saturate(64 - 64 * share));
	[branch] if (look.isOn)
		display = LensColourLook(display, look, pixel);
	[unroll] for (int k = 0; k < LENS_WINDOWS; k++)
	{
		[branch] if (windows[k].hasOutline)
			display = LensDrawWindow(display, windows[k], uv, size);
	}
	return display;
}

/// Contrast and colour of the glass, on linear light. Clipped white stays white.
float3 LensGrade(float3 c, LensScreen S)
{
	float3 plain = c;
	float white = smoothstep(2.5, 8, LensMax(c));
	float bright = saturate(LensLuma(c) * 1.2);
	c *= lerp(1, float3(1 + 0.07 * S.warmth, 1 + 0.01 * S.warmth, 1 - 0.13 * S.warmth), 0.35 + 0.65 * bright);
	return lerp(c * pow(max(LensLuma(c), 1e-4) / 0.3, -S.veil), plain, white);
}

/// Focus bracket at a point of the finished picture: light corner marks with a dark outline.
float3 LensDrawMark(float3 display, float2 uv, float2 size, float2 mark)
{
	float unit = size.y / 1080;
	float2 d = abs((uv - mark) * size) / unit;
	const float2 box = float2(34, 25);
	const float arm = 11;
	float2 off = abs(d - box);
	float2 beyond = float2(max(box.x - arm - d.x, d.x - box.x), max(box.y - arm - d.y, d.y - box.y));
	float away = min(max(off.y, beyond.x), max(off.x, beyond.y));
	float dark = saturate(2.6 - away) * 0.4;
	float light = saturate(1.35 - away) * 0.88;
	return lerp(lerp(display, 0.04, dark), 0.95, light);
}

/// A colour of the display as the light the screen shows, the scale of LensToScreenLight.
float3 LensGameShown(float3 c)
{
	c = saturate(c);
	return c * c;
}

/// Display values to light with a square instead of a power. LensGameScreen and a square root undo it.
float3 LensGameLight(float3 c)
{
	c = LensGameShown(c);
	return c / (1.1 - LensMax(c));
}

/// Light as the screen shows it, before the square root. Light above 10 burns out to white.
float3 LensGameScreen(float3 c)
{
	float top = LensMax(c);
	return lerp(c * (1.1 / (1 + top)), 1, saturate((top - 10) / (top + 30)));
}

/// Full-screen pass while playing: vignette and tone.
float3 LensGameScreenPass(Texture2D<float4> screenTex, SamplerState linearClamp, float2 uv, float2 size, LensScreen S)
{
	LensFrame F = (LensFrame)0;
	F.size = size;
	float3 light = LensGameLight(screenTex.SampleLevel(linearClamp, uv, 0).rgb);
	light = LensGrade(light, S) * LensVignette(LensField(uv, F), S, F);
	return sqrt(saturate(LensGameScreen(light)));
}

/// Where red, green and blue lie on the spectrum that lateral colour spreads from -1 to 1.
static const float3 LENS_BAND_CENTRE = float3(0.42, 0, -0.42);
/// Half width of each band. They overlap, so a hard edge runs through soft mixed hues instead of three separate copies.
static const float3 LENS_BAND_WIDTH = float3(0.58, 0.45, 0.58);
/// One run of LensComposite: how far beside the pixel it reads, before distortion, and its share in red, green and blue.
struct LensFringeTap
{
	float2 shift;
	float3 weight;
};

/// Distance between red and green, and between green and blue, for chroma 1 one field unit off the axis, in field units.
static const float LENS_FRINGE = 0.0042;
/// Every other tap moves by this many pixels one way, the rest the other way, once the colours are clearly apart.
static const float2 LENS_TAP_SPREAD = float2(0.28, 0.16);
/// Colour left next to clipped white in a sunlit picture.
static const float LENS_FRINGE_BY_DAY = 0.55;

/// Shift between neighbouring colours at a place of the picture. It starts late and grows towards the border.
float2 LensFringeShift(float2 f, float chroma, float chromaAxis)
{
	float r2 = LensSpread(f);
	float2 along = f * sqrt(r2 / max(dot(f, f), 1e-6)) * float2(1, 1 - chromaAxis);
	return LENS_FRINGE * chroma * along * (0.05 + 0.95 * r2);
}

/// Taps that LensAberration needs for this shift.
int LensFringeTaps(float2 shift, bool isMoving, LensFrame F)
{
	float apart = length(shift) * F.size.y;
	return apart < 0.25 ? 1 : isMoving ? 3 : clamp(2 * (int)ceil(apart) + 1, 5, 9);
}

/// Lateral colour in a few taps. Red, green and blue get the same soft tent, each moved by one shift, so an edge runs through
/// blends of all three instead of three copies.
LensFringeTap LensAberration(int index, int count, float2 shift, LensFrame F)
{
	float place = (index - 0.5 * (count - 1)) * 6 / (count + 1);
	LensFringeTap T;
	T.shift = shift * place / (2 * LensHalfFrame(F)) + (index % 2 == 0 ? 1 : -1) * LENS_TAP_SPREAD * smoothstep(0.25, 0.7, length(shift) * F.size.y) / F.size;
	T.weight = saturate(1 - 0.5 * abs(place - float3(1, 0, -1)));
	return T;
}

/// How sunlit the picture is around a place, 0 to 1.
float LensDaylight(Texture2D<float4> farResult, SamplerState linearClamp, float2 uv, LensFrame F)
{
	float2 sum = 0;
	[unroll] for (int i = 0; i < 12; i++)
	{
		float2 dir;
		sincos(i * LENS_GOLDEN_ANGLE, dir.y, dir.x);
		float4 light = farResult.SampleLevel(linearClamp, uv + dir * sqrt((i + 0.5) / 12) * 0.3 * float2(F.size.y / F.size.x, 1), 0);
		sum += float2(LensLuma(LensToScreenLight(light.rgb / max(light.a, 1e-5))), 1) * saturate(light.a * 1e4);
	}
	return smoothstep(0.06, 0.3, sum.x / max(sum.y, 1e-3));
}

/// LensDaylight from the sharp picture, for the blur of the game.
float LensDaylightOf(Texture2D<float4> sceneTex, SamplerState linearClamp, float2 uv, LensFrame F)
{
	float sum = 0;
	[unroll] for (int i = 0; i < 12; i++)
	{
		float2 dir;
		sincos(i * LENS_GOLDEN_ANGLE, dir.y, dir.x);
		sum += LensLuma(LensToScreenLight(LensFromDisplay(sceneTex.SampleLevel(linearClamp, uv + dir * sqrt((i + 0.5) / 12) * 0.3 * float2(F.size.y / F.size.x, 1), 0).rgb))) / 12;
	}
	return smoothstep(0.06, 0.3, sum);
}

/// Joins the taps. colour is their sum by weight, plain the sum by the weight of all three channels, bright the brightest luma of a tap.
/// Next to bright surfaces in sunlight the fringe loses colour but stays soft.
float3 LensAberrationJoin(float3 colour, float3 plain, float bright, float daylight)
{
	return LensChannelDisplay(lerp(colour, plain, (1 - LENS_FRINGE_BY_DAY) * daylight * smoothstep(0.25, 1.2, bright)));
}

/// Taps over the soft spot that an open lens draws instead of a point.
static const int LENS_SPOT_TAPS = 12;
/// Blur radius in soft spots from which the spot no longer shows.
static const float LENS_SPOT_LOST = 2.5;

/// Radius of that spot in field units: the glass is sharpest on the axis and evenly soft from the middle of the picture on.
/// radius is the distance from the axis.
float LensSpot(float radius, LensParams L)
{
	return 0.0024 * L.softness * L.opening * (0.42 + saturate(4 * radius));
}

/// One tap of the soft spot, a sharp core in a faint halo for every channel. shift parts the colours as in LensAberration.
LensFringeTap LensSpotTap(int index, float spot, float2 shift, LensFrame F)
{
	float reach = length(shift);
	float2 axis = reach > 1e-6 ? shift / reach : float2(1, 0);
	float2 p = LensTap(index, LENS_SPOT_TAPS);
	float away = length(p);
	p *= away * float2(spot + reach, spot);
	float3 x = (p.x - reach * float3(1, 0, -1)) / spot;
	float3 d2 = x * x + p.y * p.y / (spot * spot);
	float3 halo = saturate(1 - d2);
	LensFringeTap T;
	T.shift = (axis * p.x + float2(-axis.y, axis.x) * p.y) / (2 * LensHalfFrame(F));
	T.weight = away * away * (exp(-7 * d2) + 0.25 * halo * halo);
	return T;
}

/// Whether the soft spot shows at a place of the picture: something near it is close enough to the focus plane.
bool LensHasSpot(Texture2D<float4> depthTex, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 f, float spot, float4 distortion, LensParams L, LensFrame F, LensFrame G)
{
	if (spot * F.size.y <= 0.8)
		return false;
	float least = 1;
	[loop] for (int k = 0; k < 9; k++)
	{
		float2 at = LensWarp(LensFieldToUv(f + (k < 8 ? normalize(LensTap(k, 8)) * spot : 0), G), distortion, G);
		least = min(least, abs(LensCoc(depthTex.SampleLevel(pointClamp, at + depthOffset, 0).x * depthScale, at, L, F)));
	}
	return least * LENS_MAX_COC < LENS_SPOT_LOST * spot;
}

/// Adds the light of the flares to the finished picture. It rolls off softly towards white and never clips with an edge.
float3 LensAddFlares(float3 display, float3 flares, float2 texel)
{
	float3 light = pow(saturate(display), 2.2);
	light += (1 - 0.85 * light) * (1 - exp(-1.15 * flares));
	return pow(light, 1 / 2.2) + LensGrain(texel) * saturate(100 * LensMax(flares));
}

/// Tone, vignetting and the focus bracket on a picture whose colours have been parted already.
float3 LensGlassFinish(float3 joined, float vignette, float2 uv, LensScreen S, LensFrame F)
{
	float3 display = LensToDisplay(LensGrade(LensFromDisplay(joined), S));
	display = LensDim(display, vignette) + LensGrain(floor(uv * F.size)) * saturate(64 - 64 * vignette);
	return S.hasMark ? LensDrawMark(display, uv, F.size, S.mark) : display;
}

/// Distance between neighbouring colours in pixels up to which the taps of a pixel share the colours beside an outline. The middle one finds them.
static const float LENS_SPLIT_REACH = 0.8;

/// What surrounds a pixel, as far as the taps of its colour fringe reach: LensComposite is needed only for LENS_MIXED.
static const int LENS_MIXED = 0;
/// Nothing is blurred.
static const int LENS_ALL_SHARP = 1;
/// Everything lies so far out of focus that the half resolution background covers it.
static const int LENS_ALL_BLURRED = 2;
/// One surface without an outline, blurred by less than the background layer can draw.
static const int LENS_ALL_SOFT = 3;
/// Distance between neighbouring colours in pixels up to which the search covers all taps.
static const float LENS_KIND_REACH = 1.35;

int LensKindOf(Texture2D<float4> depthTex, Texture2D<float4> nearResult, Texture2D<float4> farResult, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, out float radius, LensParams L, LensFrame F)
{
	float2 depthSize, layerSize;
	depthTex.GetDimensions(depthSize.x, depthSize.y);
	nearResult.GetDimensions(layerSize.x, layerSize.y);
	float2 at = floor((uv + depthOffset) * depthSize), low = LensNearUv(uv, layerSize.y);
	float2 depths = float2(1e9, 0);
	float cover = 0;
	[loop] for (int row = 0; row < 4; row++)
		[unroll] for (int i = 0; i < 4; i++)
		{
			float4 four = depthTex.Gather(pointClamp, (at + 2 * float2(i, row) - 2) / depthSize);
			depths = float2(min(depths.x, min(min(four.x, four.y), min(four.z, four.w))), max(depths.y, max(max(four.x, four.y), max(four.z, four.w))));
		}
	[unroll] for (int k = 0; k < 4; k++)
	{
		float4 four = nearResult.GatherAlpha(pointClamp, low + (float2(k % 2, k / 2) * 2 - 1) / layerSize);
		cover = max(cover, max(max(four.x, four.y), max(four.z, four.w)));
	}
	float maxPx = LENS_MAX_COC * F.size.y;
	float closest = LensCoc(depths.x * depthScale, uv, L, F) * maxPx, farthest = LensCoc(depths.y * depthScale, uv, L, F) * maxPx;
	radius = abs(LensCoc(depthTex.SampleLevel(pointClamp, uv + depthOffset, 0).x * depthScale, uv, L, F)) * maxPx;
	if (cover > 1e-3 || nearResult.Load(int3(LENS_LAMPS, 0, 0)).x <= 0)
		return LENS_MIXED;
	if (max(farthest, -closest) <= 0.4)
		return LENS_ALL_SHARP;
	if (closest >= 2.6)
		return LENS_ALL_BLURRED;
	return !F.isMoving && farthest - closest < 0.8 && max(farthest, -closest) < 1.8 ? LENS_ALL_SOFT : LENS_MIXED;
}

/// The picture through the glass: distortion, lateral colour, vignetting and tone on top of the
/// composite. Every sample runs the whole composite, so there are few of them and only where colours part.
float3 LensThroughGlass(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, Texture2D<float4> nearResult, bool hasNear, Texture2D<float4> farResult,
	SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, float2 uv, LensParams L, LensFrame F, LensScreen S)
{
	LensFrame G = (LensFrame)0;
	G.size = F.size;
	float2 f = LensField(uv, G);
	float2 shift = LensFringeShift(f, S.chroma, S.chromaAxis);
	int taps = LensFringeTaps(shift, F.isMoving, G);
	float spot = F.isMoving ? 0 : LensSpot(sqrt(LensSpread(f)), L);
	bool isSoft = LensHasSpot(depthTex, pointClamp, depthScale, depthOffset, f, spot, S.distortion, L, F, G);
	if (isSoft)
		taps = LENS_SPOT_TAPS;
	float edgeSoft = L.softness > 0 ? 0 : S.edgeSoft;
	float2 seen = LensWarp(uv, S.distortion, G);
	float2 film = LensFilmLight(nearResult, hasNear, farResult, seen, (int2)(uv * F.size), L);
	float3 glow = LensStrayLight(nearResult, hasNear, farResult, linearClamp, seen, film.y, L);
	float2 held = LensSharpFlameAt(sceneTex, depthTex, linearClamp, pointClamp, depthScale, depthOffset, LensWarp(uv, S.distortion, G), shift, L, F);
	float inFlame = LensFlameOver(sceneTex, depthTex, nearResult, hasNear, linearClamp, pointClamp, depthScale, depthOffset, seen, L, F);
	float3 colour = 0, plain = 0, weight = 0;
	float bright = 0;
	int kind = LENS_MIXED;
	float radius = 0;
	LensRimSplit split = (LensRimSplit)0;
	[branch] if (!isSoft && hasNear && length(shift) * F.size.y <= LENS_KIND_REACH && all(held <= 0))
		kind = LensKindOf(depthTex, nearResult, farResult, pointClamp, depthScale, depthOffset, seen, radius, L, F);
	[loop] for (int n = 0; n < taps; n++)
	{
		int i = (n + taps / 2) % taps;
		split.isKnown = split.isKnown && !isSoft && length(shift) * F.size.y < LENS_SPLIT_REACH;
		LensFringeTap tap;
		[branch] if (isSoft)
			tap = LensSpotTap(i, spot, shift, G);
		else
			tap = LensAberration(i, taps, shift, G);
		float2 at = LensWarp(uv + tap.shift, S.distortion, G);
		LensSharpTap sharp = { isSoft ? 0 : shift, taps, edgeSoft };
		float3 display;
		[branch] if (kind == LENS_ALL_SHARP)
		{
			display = LensAberrationSharp(sceneTex, linearClamp, at, shift, taps, edgeSoft, G);
			[branch] if (any(glow > 0))
				display = LensToDisplay(LensWithGlow(LensFromDisplay(display), glow));
		}
		else if (kind == LENS_ALL_SOFT)
		{
			float3 darkest, brightest;
			display = LensToDisplay(LensWithGlow(LensFromScreenLight(LensRimAlone(sceneTex, pointClamp, at, radius, 0, darkest, brightest, G)), glow));
		}
		else if (kind == LENS_ALL_BLURRED)
		{
			float2 layerSize;
			farResult.GetDimensions(layerSize.x, layerSize.y);
			float4 behind = LensBicubic(farResult, linearClamp, at, layerSize);
			display = LensToDisplay(LensWithGlow(behind.rgb / max(behind.a, 1e-6), glow));
		}
		else
			display = LensComposite(0, sceneTex, depthTex, nearResult, hasNear, farResult, linearClamp, pointClamp, depthScale, depthOffset, at, glow, held, inFlame, sharp, split, L, F);
		float3 light = LensChannelLight(display);
		colour += light * tap.weight;
		plain += light * dot(tap.weight, 1.0);
		weight += tap.weight;
		bright = max(bright, LensLuma(light));
	}
	float daylight = 0;
	[branch] if (bright > 0.25)
		daylight = LensDaylight(farResult, linearClamp, uv, G);
	float3 joined = LensAberrationJoin(colour / weight, plain / dot(weight, 1.0), bright, daylight);
	float vignette = LensVignette(f, S, G);
	float3 finished = LensFromDisplay(joined);
	[branch] if (film.x > 0)
		finished += LensFilmHalation(film.x, finished, L);
	float3 display = LensToDisplay(LensGrade(finished, S));
	return LensDim(display, vignette) + LensGrain(floor(uv * F.size)) * saturate(64 - 64 * vignette);
}

/// 0, which the compiler cannot know. Codes changed by it are unpacked anew: kept from the start of the pass, everything the flares
/// need would fill the registers while the picture is computed and slow down every pixel.
uint LensAnew(float3 display)
{
	return display.r < -1 ? 1 : 0;
}

/// What lies on top of LensThroughGlass: the flares and the focus bracket.
float3 LensOnGlass(float3 display, Texture2D<float4> nearResult, bool hasNear, float2 uv, LensParams L, LensFrame F, LensScreen S)
{
	float3 flares = hasNear ? LensFlareElements(nearResult, uv, L, F) : 0;
	[branch] if (any(flares > 0))
		display = LensAddFlares(display, flares, floor(uv * F.size));
	return S.hasMark ? LensDrawMark(display, uv, F.size, S.mark) : display;
}

/// Full-screen pass after tone mapping: distortion, lateral colour, edge softness, vignetting, tone and the focus bracket.
/// screenTex holds gamma encoded values in 0..1. windows holds the codes of the power windows, which also work without a
/// lens but not while playing. The same goes for the colour look.
float3 LensScreenPass(Texture2D<float4> screenTex, SamplerState linearClamp, float2 uv, float2 size, LensScreen S, float3 windows[LENS_WINDOWS], LensLook look)
{
	bool hasWindows = max(max(windows[0].x, windows[1].x), max(windows[2].x, windows[3].x)) >= LENS_WINDOW_TAG;
	if (!S.isActive)
	{
		float3 plain = screenTex.SampleLevel(linearClamp, uv, 0).rgb;
		[branch] if (hasWindows)
			plain = LensWindows(plain, 1, windows, look, uv, size);
		else if (look.isOn)
			plain = LensColourLook(plain, look, floor(uv * size));
		return plain;
	}
	[branch] if (S.isGame)
		return LensGameScreenPass(screenTex, linearClamp, uv, size, S);
	LensFrame F = (LensFrame)0;
	F.size = size;
	float2 f = LensField(uv, F);
	float4 k = S.distortion;
	float r2 = LensSpread(f);
	float2 along = f * sqrt(r2 / max(dot(f, f), 1e-6)) * float2(1, 1 - S.chromaAxis);
	float2 shift = 0.011 * S.chroma * along * (0.05 + 0.95 * r2);
	float softness = 0.0045 * S.edgeSoft * smoothstep(0.12, 1, r2);
	float vignette = LensVignette(f, S, F);
	float reach = length(shift);
	float spread = max(reach, softness) * size.y;

	float3 light = 0;
	if (spread < 0.08)
		light = LensFromDisplay(LensCatmullRom(screenTex, linearClamp, LensWarp(uv, k, F), size));
	else
	{
		float2 axis = reach > 1e-6 ? shift / reach : float2(1, 0);
		float blur = max(1.4 * softness, 0.3 / size.y);
		bool isWide = S.isMoving || max(blur, 0.4 * reach) * size.y > 3;
		int taps = S.isMoving ? 24 : isWide ? 64 : clamp((int)ceil(6 + 2 * spread), 12, 24);
		float3 width = sqrt(LENS_BAND_WIDTH * LENS_BAND_WIDTH * reach * reach + blur * blur);
		float2 extent = float2(reach + blur, 1.4 * softness);
		float3 weight = 0;
		[loop] for (int i = 0; i < taps; i++)
		{
			float2 p = (float2((i + 0.5) / taps, frac(i * 0.61803399 + 0.5)) * 2 - 1) * extent;
			float3 away = (p.x - LENS_BAND_CENTRE * reach) / width;
			float3 w = saturate(1 - away * away - p.y * p.y / (blur * blur));
			w *= w;
			float2 tapUv = LensWarp(LensFieldToUv(f + axis * p.x + float2(-axis.y, axis.x) * p.y, F), k, F);
			float3 c = isWide ? screenTex.SampleLevel(linearClamp, tapUv, 0).rgb : LensCatmullRom(screenTex, linearClamp, tapUv, size);
			light += LensChannelLight(c) * w;
			weight += w;
		}
		light = LensFromDisplay(LensChannelDisplay(light / weight));
	}
	float3 display = LensToDisplay(LensGrade(light, S));
	[branch] if (hasWindows)
		display = LensWindows(display, vignette, windows, look, uv, size);
	else
	{
		display = LensDim(display, vignette) + LensGrain(floor(uv * size)) * saturate(64 - 64 * vignette);
		[branch] if (look.isOn)
			display = LensColourLook(display, look, floor(uv * size));
	}
	return S.hasMark ? LensDrawMark(display, uv, size, S.mark) : display;
}

/// Most lamps that get a flare while playing.
static const int LENS_GAME_LAMPS = 4;
/// Steps of the coverage that the foreground layer keeps in the whole part of its alpha.
static const float LENS_GAME_STEPS = 7;
/// Widest foreground blur while playing, as a fraction of LENS_MAX_COC. The rest of the alpha must stay below 1.
static const float LENS_GAME_WIDEST = 0.98;

/// Whether the codes ask for the quality made for playing.
bool LensCodesAreGame(uint4 code)
{
	return code.z / LENS_QUALITY_FROM % 5 == 2;
}

/// Focus distance at a place of the image, bent by the field curvature.
float LensGameFocus(float2 uv, LensParams L, LensFrame F)
{
	return F.focusDistance / (1 + 0.6 * L.fieldCurve * LensSpread(LensField(uv, F)));
}

/// LensCoc for four depths at once.
float4 LensGameCoc(float4 depth, float focus, LensFrame F)
{
	float4 coc = F.blur / LENS_MAX_COC * (1 - focus / max(depth, 1e-3));
	float4 t = saturate((depth - LENS_GAME_SHARP) / (LENS_GAME_SOFT - LENS_GAME_SHARP));
	coc *= coc < 0 ? LENS_GAME_FRONT * t * t * (3 - 2 * t) : 1;
	return clamp(coc, -LENS_GAME_WIDEST, 1);
}

/// Rows and columns of the gather for a blur radius in layer texels.
int2 LensGameGrid(float radius)
{
	return radius < 2.5 ? int2(4, 3) : radius < 6 ? int2(6, 4) : radius < 13 ? int2(8, 5) : int2(10, 6);
}

/// Distance between the taps in layer texels.
float2 LensGameSpacing(float radius, LensParams L)
{
	int2 grid = LensGameGrid(radius);
	return 1.7 * radius * float2(1 / (L.squeeze * grid.y), 1.0 / grid.x);
}

/// Clipped samples of a footprint: rgb is their weighted light, a the brightest channel of it. screen is their screen light, top its brightest channel.
float4 LensGameClipped(float3 screen, float top, float weight)
{
	float perLight = 1 / (1.1 - top);
	return float4(screen, top) * perLight * weight * smoothstep(2, 7, top * perLight);
}

/// Hue of the flame around a clipped light, and how much the light gets back of what the display has cut off: small warm lamps
/// before something darker, and a little for any glint in the dark, which is returned in glint.
float4 LensGameLamp(Texture2D<float4> sceneTex, SamplerState linearClamp, float2 uv, out float glint, LensParams L, LensFrame F)
{
	float2 aspect = float2(F.size.y / F.size.x, 1);
	float3 flame = 0;
	float warm = 0, lit = 1e-3, mean = 0;
	[unroll] for (int i = 0; i < 10; i++)
	{
		float2 dir;
		sincos(i * LENS_GOLDEN_ANGLE, dir.y, dir.x);
		float3 display = saturate(sceneTex.SampleLevel(linearClamp, uv + dir * (0.002 + 0.005 * i) * aspect, 0).rgb);
		float w = smoothstep(0.55, 0.85, display.r) * smoothstep(0.12, 0.35, display.r - display.b);
		flame += display * display * w;
		warm += w;
		lit += smoothstep(0.75, 0.95, display.r);
		mean += LensLuma(display * display) / 10;
	}
	float isWarm = saturate(3 * warm / lit) * smoothstep(0.5, 0.2, mean);
	glint = 2.5 * L.highlight * smoothstep(0.2, 0.05, mean) * (1 - isWarm);
	return float4(flame / max(LensMax(flame), 1e-4), isWarm);
}

/// Half width of the surroundings searched for sky while playing, in picture heights.
static const float LENS_GAME_BACKDROP = 0.05;

/// Step 1 while playing. The four pixels of the texel decide what it shows; twelve more taps, each in a row and column of its
/// own, widen the footprint to the distance between the gather taps. Foreground: rgb is premultiplied by the coverage, a holds the coverage in steps plus
/// the blur radius. Background as in LensLayers.
LensLayers LensGamePrefilter(Texture2D<float4> sceneTex, Texture2D<float4> depthTex, SamplerState linearClamp, SamplerState pointClamp,
	float depthScale, float2 depthOffset, float2 uv, float pixelsPerTexel, LensParams L, LensFrame F)
{
	static const float2 inner[4] = { float2(-1, -1), float2(1, -1), float2(-1, 1), float2(1, 1) };
	static const float2 outer[12] = { float2(-0.917, -0.583), float2(-0.750, 0.250), float2(-0.583, -0.917), float2(-0.417, -0.083), float2(-0.250, 0.750), float2(-0.083, -0.417),
		float2(0.083, 0.417), float2(0.250, -0.750), float2(0.417, 0.083), float2(0.583, 0.917), float2(0.750, -0.250), float2(0.917, 0.583) };
	float2 texel = 1 / F.size;
	float maxPx = LENS_MAX_COC * F.size.y;
	float focus = LensGameFocus(uv, L, F);
	float2 depthSize;
	depthTex.GetDimensions(depthSize.x, depthSize.y);
	float3 farSum = 0, farScreen = 0, nearSum = 0, sharpSum = 0;
	float4 clipped = 0, behind = 0;
	float farTotal = 0, nearTotal = 0, nearCoc = 0, sharpTotal = 0, darkest = 1, brightest = 0;
	float3 skyLight = 0;
	float seen = 0;
	float2 blue = 0;
	int i;
	float4 depths = depthTex.Gather(pointClamp, floor((uv + depthOffset) * depthSize + 0.5) / depthSize).wzxy * depthScale;
	float4 coc = LensGameCoc(depths, focus, F);
	float4 farWeight = saturate(coc * maxPx), nearWeight = smoothstep(0.5, 1.5, -coc * maxPx);
	[unroll] for (i = 0; i < 4; i++)
	{
		float3 screen = LensGameShown(sceneTex.SampleLevel(linearClamp, uv + inner[i] * 0.25 * pixelsPerTexel * texel, 0).rgb);
		float top = LensMax(screen);
		float3 light = screen / (1.1 - top);
		farSum += light * farWeight[i];
		farScreen += screen * farWeight[i];
		clipped += LensGameClipped(screen, top, farWeight[i]);
		nearSum += light * nearWeight[i];
		sharpSum += light * (nearWeight[i] > 0 ? 0 : 0.25);
		darkest = min(darkest, top);
		brightest = max(brightest, top);
	}
	farTotal = dot(farWeight, 1.0);
	nearTotal = dot(nearWeight, 1.0);
	nearCoc = -dot(nearWeight, coc);
	sharpTotal = 0.25 * dot((float4)(nearWeight <= 0), 1.0);
	float4 isSky = depths >= LENS_SKY ? farWeight : 0;
	behind = float4(dot(isSky, 1.0), dot(isSky, coc), dot(farWeight - isSky, 1.0), dot(farWeight - isSky, coc));
	skyLight = all(depths >= LENS_SKY) ? float3(brightest, 1, smoothstep(0.25, 0.1, brightest)) : 0;
	blue = skyLight.y * float2(min(farScreen.b, farScreen.r), farScreen.r);
	float covered = 0.25 * nearTotal, places = 1;
	bool isFar = farTotal > 0.25;

	float radius = max(isFar ? dot(farWeight, coc) / farTotal : 0, nearTotal > 0 ? nearCoc / nearTotal : 0);
	float farthest = LensGameCoc(LENS_SKY_FROM.z, focus, F).x;
	float steady = lerp(radius, farthest, smoothstep(0.6, 0.8, radius / max(farthest, 1e-5)) * (nearTotal > 0 ? 0 : 1));
	float2 width = 2.3 * LensGameSpacing(steady * maxPx / pixelsPerTexel, L) * pixelsPerTexel;
	width = clamp(width, pixelsPerTexel, 14 * pixelsPerTexel);
	[branch] if (width.y > 1.25 * pixelsPerTexel)
	{
		float share = saturate(width.y / pixelsPerTexel - 1.25);
		float middle = 1 - 0.75 * share;
		farSum *= middle;
		farScreen *= middle;
		farTotal *= middle;
		clipped *= middle;
		behind *= middle;
		nearSum *= middle;
		nearCoc *= middle;
		nearTotal *= middle;
		covered *= middle;
		places = middle;
		[unroll] for (i = 0; i < 12; i++)
		{
			float2 at = uv + outer[i] * 0.5 * width * texel;
			float3 screen = LensGameShown(sceneTex.SampleLevel(linearClamp, at, 0).rgb);
			float top = LensMax(screen);
			float3 light = screen / (1.1 - top);
			float4 four = depthTex.Gather(pointClamp, at + depthOffset) * depthScale;
			float4 far = four >= LENS_SKY ? 1 : 0;
			float depth = four.x, isAllSky = all(far > 0) ? 1 : 0;
			float c = LensGameCoc(depth, focus, F).x;
			float f = isFar ? share * saturate(c * maxPx) * saturate(3 * c / radius - 1) : 0;
			float n = nearTotal > 0 ? share * smoothstep(0.5, 1.5, -c * maxPx) : 0;
			farSum += light * f;
			farScreen += screen * f;
			clipped += LensGameClipped(screen, top, f);
			farTotal += f;
			behind += (depth >= LENS_SKY ? float4(1, c, 0, 0) : float4(0, 0, 1, c)) * f;
			seen += dot(far, 1.0);
			skyLight += float3(top, 1, smoothstep(0.25, 0.1, top)) * isAllSky;
			blue += float2(min(screen.b, screen.r), screen.r) * isAllSky;
			nearSum += light * n;
			nearCoc -= c * n;
			nearTotal += n;
			covered += 0.25 * n;
			places += 0.25 * share;
			darkest = f > 0 ? min(darkest, top) : darkest;
			brightest = f > 0 ? max(brightest, top) : brightest;
		}
	}
	else if (isFar)
		[unroll] for (i = 0; i < 4; i++)
		{
			float2 aside = inner[i].yx * float2(1, -1) * float2(1, i % 3 ? 1.5 : 2.5) * pixelsPerTexel * texel;
			float4 around = depthTex.Gather(pointClamp, uv + aside + depthOffset) * depthScale;
			float4 c = LensGameCoc(around, focus, F);
			float4 w = saturate(3 * c / radius - 1);
			float4 sky = around >= LENS_SKY ? w : 0;
			behind += float4(dot(sky, 1.0), dot(sky, c), dot(w - sky, 1.0), dot(w - sky, c));
			float3 shown = LensGameShown(sceneTex.SampleLevel(linearClamp, uv + aside, 0).rgb);
			float top = LensMax(shown);
			skyLight += all(around >= LENS_SKY) ? float3(top, 1, smoothstep(0.25, 0.1, top)) : 0;
			blue += all(around >= LENS_SKY) ? float2(min(shown.b, shown.r), shown.r) : 0;
			darkest = LensMax(w.xyz) > 0 ? min(darkest, top) : darkest;
			brightest = LensMax(w.xyz) > 0 ? max(brightest, top) : brightest;
		}

	LensLayers O;
	O.nearLayer = 0;
	O.farLayer = 0;
	O.radius = 0;
	float steps = floor(covered / places * LENS_GAME_STEPS + 0.5);
	[flatten] if (steps > 0)
	{
		O.radius = min(nearCoc / nearTotal, LENS_GAME_WIDEST);
		O.nearLayer = float4(LensGameScreen(nearSum / nearTotal) * steps / LENS_GAME_STEPS, steps + O.radius);
	}
	[branch] if (isFar)
	{
		float3 screen = farScreen / farTotal;
		float skyRadius = behind.x > 0 ? behind.y / behind.x : farthest;
		float restRadius = behind.z > 0.01 ? behind.w / behind.z : skyRadius;
		float share = behind.x / max(behind.x + behind.z, 1e-3);
		float contrast = brightest - darkest;
		float byColour = lerp(share, smoothstep(0.3, 0.7, (LensMax(screen) - darkest) / max(contrast, 1e-3)), smoothstep(0.1, 0.3, contrast));
		seen += 20 * share;
		[branch] if (contrast > 0.15 && width.y <= 1.25 * pixelsPerTexel)
		{
			[unroll] for (i = 0; i < 3; i++)
			{
				float2 place = uv + LensTap(i, 3) * LENS_GAME_BACKDROP * float2(F.size.y / F.size.x, 1);
				float4 far = depthTex.Gather(pointClamp, place + depthOffset) * depthScale >= LENS_SKY ? 1 : 0;
				float3 shown = LensGameShown(sceneTex.SampleLevel(linearClamp, place, 0).rgb);
				float top = LensMax(shown);
				skyLight += all(far > 0) ? float3(top, 1, smoothstep(0.25, 0.1, top)) : 0;
				blue += all(far > 0) ? float2(min(shown.b, shown.r), shown.r) : 0;
				seen += dot(far, 1.0);
			}
		}
		float skyShown = skyLight.x / max(skyLight.y, 1);
		float isSkyColour = LensIsSkyColour(sqrt(screen), max(sqrt((blue.x + 0.1) / (blue.y + 0.1)), 0.05));
		float hasSky = saturate(seen) * smoothstep(0.6, 0.3, skyLight.z / (skyLight.y + 1));
		float a = lerp(restRadius, skyRadius, lerp(share * saturate(skyShown / max(LensMax(screen), 1e-3)), byColour * isSkyColour, hasSky));
		float isSky = hasSky * LensIsPale(farSum) * isSkyColour;
		farSum = lerp(farSum, LensFromScreenLight(screen) * farTotal, isSky);
		[branch] if (clipped.a > 0 && a * maxPx > 1 && isSky < 1)
		{
			float glint;
			float4 lamp = LensGameLamp(sceneTex, linearClamp, uv, glint, L, F);
			float isWide = smoothstep(0.002, 0.007, a * LENS_MAX_COC);
			float gain = 26 * pow(L.highlight, 2.6) * isWide;
			farSum += glint * (1 - isSky) * isWide * clipped.rgb + lamp.a * (0.75 * (clipped.a * lamp.rgb - clipped.rgb) + gain * clipped.a * lerp(clipped.rgb / clipped.a, lamp.rgb, 0.75));
		}
		O.farLayer = float4(farSum / farTotal, max(a, 4 * LENS_IN_FOCUS));
	}
	else if (sharpTotal > 0)
		O.farLayer = float4(sharpSum / sharpTotal, LENS_IN_FOCUS);
	O.farLayer.rgb *= O.farLayer.a;
	return O;
}

/// The visible pupil in iris radii: the iris is a circle with radius 1, front the ellipse that cuts it (centre, half size).
struct LensGamePupil
{
	float2 radial;
	float2 tangent;
	float4 front;
	/// Lowest and highest row of the visible part.
	float2 rows;
	/// Light over the squared distance from the centre: at the centre, rise.
	float2 fill;
	bool isShaped;
};

/// Whether the sliders for swirl or squeeze draw the discs out further than any real lens. Where they do not, playing runs
/// code of its own that knows this when it is compiled.
bool LensIsDrawnOut(LensParams L)
{
	return L.twist > 0 || L.taller > 1;
}

LensParams LensNotDrawnOut(LensParams L)
{
	L.twist = 0;
	L.taller = 1;
	return L;
}

LensGamePupil LensGamePupilAt(float2 uv, float side, LensParams L, LensFrame F)
{
	LensPupilShape S = LensPupilAt(LensField(uv, F), L, F);
	LensGamePupil O;
	O.radial = S.radial;
	O.tangent = S.tangent * S.stretch;
	O.front = L.frontStop.x > 0 ? S.front : float4(S.clipRadius - 1 + S.cut, 0, S.clipRadius, S.clipRadius);
	O.rows = float2(max(-1, O.front.y - O.front.w), min(1, O.front.y + O.front.w));
	float edge = side > 0 ? L.edge : min(-0.6 * L.edge, -0.45);
	O.fill = edge > 0 ? float2(1 - 0.75 * edge, 1.5 * edge) : float2(1 - 0.6 * edge, 1.2 * edge);
	O.isShaped = L.shape > 0.5 || L.curvature < 0.5;
	return O;
}

/// Left and right end of a row of the visible pupil.
float2 LensGameRow(float y, LensGamePupil P)
{
	float iris = sqrt(saturate(1 - y * y));
	float v = (y - P.front.y) / P.front.w;
	float front = P.front.z * sqrt(saturate(1 - v * v));
	return float2(max(-iris, P.front.x - front), min(iris, P.front.x + front));
}

/// Step 2 while playing, background. Rows of taps fill the visible pupil exactly, so none is lost and the outline is that
/// of the lens. Texels hidden by the foreground take whatever is visible around them. Premultiplied like the layer.
float4 LensGameGatherFarWith(Texture2D<float4> farTex, SamplerState linearClamp, SamplerState pointClamp, float2 uv, float2 layerSize, float2 nearby, LensParams L, LensFrame F)
{
	float maxTexels = LENS_MAX_COC * layerSize.y;
	float4 own = farTex.SampleLevel(pointClamp, uv, 0);
	bool isHidden = own.a <= 0;
	if (!isHidden && own.a * maxTexels < 0.3)
		return own;
	float reach = isHidden ? max(nearby.x, nearby.y) : clamp(nearby.y, own.a, 1.25 * own.a);
	float2 toUv = float2(1 / L.squeeze, 1) * reach * maxTexels / layerSize;
	LensGamePupil P = LensGamePupilAt(uv, 1, L, F);
	int2 grid = LensGameGrid(reach * maxTexels);
	float2 across = P.radial * toUv, along = P.tangent * toUv;
	float perReach = 1 / reach, sureFrom = 4 * maxTexels;
	float3 skyRadii = LensGameCoc(LENS_SKY_FROM.xyzz, LensGameFocus(uv, L, F), F).xyz;
	float perSky = 1 / max(skyRadii.y - skyRadii.x, 1e-5), skyFrom = skyRadii.x * perSky;
	float4 sum = 0;
	float2 sky = 0;
	float skySum = 0;
	float weight = 1e-5;
	[loop] for (int row = 0; row < grid.x; row++)
	{
		float y = lerp(P.rows.x, P.rows.y, (row + 0.5) / grid.x);
		float2 ends = LensGameRow(y, P);
		float span = max(ends.y - ends.x, 0);
		float shift = frac(row * 0.61803399 + 0.3);
		[loop] for (int column = 0; column < grid.y; column++)
		{
			float2 p = float2(lerp(ends.x, ends.y, (column + shift) / grid.y), y);
			if (P.isShaped)
				p *= LensOutline(p, L);
			float r2 = dot(p, p);
			float4 s = farTex.SampleLevel(linearClamp, uv - across * p.x - along * p.y, 0);
			float ratio = s.a * perReach;
			float scale = 1 / max(ratio, 0.4);
			float reaches = saturate(5 * (ratio - sqrt(r2)) + 1) * saturate(sureFrom * s.a) * scale * scale;
			float w = span * (P.fill.x + P.fill.y * r2) * (isHidden ? saturate(s.a * maxTexels) + 0.02 * saturate(s.a / LENS_IN_FOCUS) : reaches);
			float bright = LensMax(s.rgb), perBlur = w / max(s.a, 1e-5);
			float skyWeight = saturate(s.a * perSky - skyFrom);
			sum += float4(s.rgb * perBlur, s.a * w);
			sky += float2(bright / (s.a + bright) * w, bright * perBlur * skyWeight);
			skySum += skyWeight * w;
			weight += w;
		}
	}
	if (weight < 1e-3)
		return own;
	float solid = LensIsClose((sum.a - skyRadii.z * skySum) / max(weight - skySum, 1e-5), skyRadii);
	[branch] if (solid > 0 && skySum > 0)
	{
		float4 front = 0;
		float2 places = 0;
		float total = 0;
		[loop] for (int i = 0; i < 16; i++)
		{
			float2 p = LensTap(i, 16);
			float a = farTex.SampleLevel(linearClamp, uv - across * p.x - along * p.y, 0).a;
			float ratio = max(a * perReach, 0.4);
			float w = saturate(5 * (ratio - length(p)) + 1) / (ratio * ratio);
			front += float4(p, a, 1) * LensIsFront(a, skyRadii) * w;
			places += p * w;
			total += w;
		}
		solid *= LensIsOneSided(front, float3(places, total), reach);
	}
	sum /= weight;
	return float4(LensWithSky(sum.rgb, sky / weight, LensMax(sum.rgb), sum.a, solid, skyRadii), 1) * max(isHidden ? sum.a : own.a, 4 * LENS_IN_FOCUS);
}

float4 LensGameGatherFar(Texture2D<float4> farTex, SamplerState linearClamp, SamplerState pointClamp, float2 uv, float2 layerSize, float2 nearby, LensParams L, LensFrame F)
{
	[branch] if (LensIsDrawnOut(L))
		return LensGameGatherFarWith(farTex, linearClamp, pointClamp, uv, layerSize, nearby, L, F);
	return LensGameGatherFarWith(farTex, linearClamp, pointClamp, uv, layerSize, nearby, LensNotDrawnOut(L), F);
}

/// Step 2 while playing, foreground. Premultiplied screen light; a is how much of the lens the foreground covers.
float4 LensGameGatherNearWith(Texture2D<float4> nearTex, SamplerState pointClamp, float2 uv, float2 layerSize, float reach, LensParams L, LensFrame F)
{
	float maxTexels = LENS_MAX_COC * layerSize.y;
	if (reach * maxTexels < 0.2)
		return 0;
	float2 toUv = float2(1 / L.squeeze, 1) * reach * maxTexels / layerSize;
	float own = nearTex.SampleLevel(pointClamp, LensNearUv(uv, layerSize.y), 0).a;
	float typical = own > 0 ? max(frac(own) / reach, 0.15) : 1;
	LensGamePupil P = LensGamePupilAt(uv, -1, L, F);
	int2 grid = LensGameGrid(reach * maxTexels);
	float4 sum = 0;
	float open = 0;
	[loop] for (int row = 0; row < grid.x; row++)
	{
		float y = lerp(P.rows.x, P.rows.y, (row + 0.5) / grid.x);
		float2 ends = LensGameRow(y, P);
		float span = max(ends.y - ends.x, 0);
		float shift = frac(row * 0.61803399 + 0.3);
		[loop] for (int column = 0; column < grid.y; column++)
		{
			float2 p = float2(lerp(ends.x, ends.y, (column + shift) / grid.y), y);
			if (P.isShaped)
				p *= LensOutline(p, L);
			float r = length(p);
			float4 s = nearTex.SampleLevel(pointClamp, LensNearUv(uv + (P.radial * p.x + P.tangent * p.y) * toUv, layerSize.y), 0);
			float cover = floor(s.a) / LENS_GAME_STEPS;
			float2 ratio = max(float2(frac(s.a) / reach, typical), 0.15);
			float2 w = span * saturate(4 * (ratio - r) + 1) / (ratio * ratio);
			sum += float4(s.rgb, cover) * w.x;
			open += (1 - cover) * w.y;
		}
	}
	return sum.a > 1e-4 ? sum / (sum.a + open) : 0;
}

float4 LensGameGatherNear(Texture2D<float4> nearTex, SamplerState pointClamp, float2 uv, float2 layerSize, float reach, LensParams L, LensFrame F)
{
	[branch] if (LensIsDrawnOut(L))
		return LensGameGatherNearWith(nearTex, pointClamp, uv, layerSize, reach, L, F);
	return LensGameGatherNearWith(nearTex, pointClamp, uv, layerSize, reach, LensNotDrawnOut(L), F);
}

/// Step 3 while playing. Reads at a third of the distance between the taps, weighted 1, 1, 1 along a row and 1, 2, 3, 2, 1 across the
/// rows, cancel the pattern of the taps and its first overtone.
float4 LensGameSmoothWith(Texture2D<float4> layerTex, SamplerState linearClamp, float2 uv, float2 layerSize, float radius, float firstRow, LensParams L, LensFrame F)
{
	LensGamePupil P = LensGamePupilAt(uv, 1, L, F);
	int2 grid = LensGameGrid(radius);
	float across = min(1, P.front.x + P.front.z) - max(-1, P.front.x - P.front.z);
	float2 along = radius / 3 * float2(0.85 * across / grid.y, (P.rows.y - P.rows.x) / grid.x);
	float2 step_ = clamp(along * float2(1 / L.squeeze, 1), 0.35, 6) / layerSize;
	float2 inRow = float2(step_.x, 0), acrossRows = float2(0, step_.y);
	if (L.twist > 0)
	{
		inRow = clamp(along.x * P.radial * float2(1 / L.squeeze, 1), -6, 6) / layerSize;
		acrossRows = clamp(along.y * P.tangent * float2(1 / L.squeeze, 1), -6, 6) / layerSize;
	}
	float4 sum = 0;
	[unroll] for (int i = 0; i < 15; i++)
	{
		int2 at = int2(i % 3, i / 3) - int2(1, 2);
		float2 place = uv + at.x * inRow + at.y * acrossRows;
		place.y = max(place.y, firstRow / layerSize.y);
		sum += layerTex.SampleLevel(linearClamp, place, 0) * ((3 - abs(at.y)) / 27.0);
	}
	return sum;
}

float4 LensGameSmooth(Texture2D<float4> layerTex, SamplerState linearClamp, float2 uv, float2 layerSize, float radius, float firstRow, LensParams L, LensFrame F)
{
	[branch] if (LensIsDrawnOut(L))
		return LensGameSmoothWith(layerTex, linearClamp, uv, layerSize, radius, firstRow, L, F);
	return LensGameSmoothWith(layerTex, linearClamp, uv, layerSize, radius, firstRow, LensNotDrawnOut(L), F);
}

/// What the first pass writes into the lamp rows while playing: the clipped light of one image block. First row: hue and
/// lit area in squared picture heights. Second row: centre of the light, mean light of the block, half height of the light.
float4 LensGameBlock(Texture2D<float4> sceneTex, SamplerState linearClamp, int2 texel, LensParams L, LensFrame F)
{
	int2 blocks = LensLampBlocks(F.size);
	if (L.flareGain <= 0 || texel.x >= blocks.x * blocks.y)
		return 0;
	float2 block = float2(texel.x % blocks.x, texel.x / blocks.x);
	const int side = 52;
	static const int together = 13;
	float3 place = 0, hue = 0;
	float squares = 0, mean = 0;
	[loop] for (int row = 0; row < side; row++)
		[loop] for (int start = 0; start < side; start += together)
		{
			float3 display[together];
			int i;
			[unroll] for (i = 0; i < together; i++)
				display[i] = saturate(sceneTex.SampleLevel(linearClamp, (block + (float2(start + i, row) + 0.5) / side) / blocks, 0).rgb);
			mean += min(LensLuma(LensGameLight(display[row % together])), 3) * together / (side * side);
			[unroll] for (i = 0; i < together; i++)
			{
				float2 inside = (float2(start + i, row) + 0.5) / side;
				float top = LensMax(display[i]);
				float light = smoothstep(0.9, 0.98, top) * LensLampTrust(display[i]);
				place += float3(inside, 1) * light;
				squares += inside.y * inside.y * light;
				float room = saturate(1.05 - LensLuma(display[i]));
				hue += display[i] * display[i] * (smoothstep(0.7, 0.97, top) * room * room * room + 1e-3 * light);
			}
		}
	if (place.z <= 0)
		return texel.y == 0 ? 0 : float4(0, 0, mean, 0);
	float2 centre = place.xy / place.z;
	float tall = sqrt(max(squares / place.z - centre.y * centre.y, 0)) / blocks.y;
	return texel.y == 0 ? float4(hue / max(LensMax(hue), 1e-6), place.z / (side * side * blocks.y * blocks.y))
		: float4((block + centre) / blocks - 0.5, mean, 2 * tall);
}

/// Second pass while playing: the strongest lamps. The block with the most light in its neighbourhood speaks for the lamp
/// and collects what lies in the blocks beside it, so a lamp that crosses a border keeps its light and its place. A lamp
/// hardly stronger than the first one left out is faded, so none appears or goes at once.
float4 LensGameLamps(Texture2D<float4> nearTex, int2 texel, float2 layerSize)
{
	if (texel.x >= LENS_GAME_LAMPS)
		return 0;
	int2 blocks = LensLampBlocks(layerSize);
	int columns = blocks.x * blocks.y;
	float aspect = layerSize.x / layerSize.y;
	float frame = 0;
	int i, k;
	[loop] for (i = 0; i < columns; i++)
		frame += nearTex.Load(int3(i, 1, 0)).z / columns;
	float day = smoothstep(0.08, 0.2, frame);
	LensLamp best[LENS_GAME_LAMPS + 1];
	[unroll] for (k = 0; k <= LENS_GAME_LAMPS; k++)
		best[k] = (LensLamp)0;
	[loop] for (i = 0; i < columns; i++)
	{
		float4 a = nearTex.Load(int3(i, 0, 0));
		if (a.a < 4e-6)
			continue;
		float4 b = nearTex.Load(int3(i, 1, 0));
		int2 block = int2(i % blocks.x, i / blocks.x);
		bool isLargest = true;
		float outside = 0;
		float4 sum = float4(b.xy, b.w, 1) * a.a;
		float3 hue = a.rgb * a.a;
		[loop] for (k = 0; k < 9; k++)
		{
			int2 beside = block + int2(k % 3, k / 3) - 1;
			if (k == 4 || any(beside < 0) || any(beside >= blocks))
				continue;
			int j = beside.y * blocks.x + beside.x;
			float4 c = nearTex.Load(int3(j, 0, 0));
			if (c.a <= 0)
				continue;
			float4 d = nearTex.Load(int3(j, 1, 0));
			isLargest = isLargest && (c.a < a.a || (c.a == a.a && j > i));
			float together = smoothstep(0.075, 0.035, length((d.xy - b.xy) * float2(aspect, 1)));
			sum += float4(d.xy, d.w, 1) * c.a * together;
			hue += c.rgb * c.a * together;
			outside += c.a * (1 - together);
		}
		if (!isLargest)
			continue;
		LensLamp lamp = (LensLamp)0;
		lamp.color = hue / max(LensMax(hue), 1e-9);
		lamp.position = sum.xy / sum.w + 0.5;
		lamp.size = sum.z / sum.w;
		float warmth = smoothstep(0.6, 0.3, lamp.color.b);
		lamp.flame = warmth;
		float flux = 8.9 * sum.w;
		float compact = smoothstep(0.012, 0.004, sum.w);
		lamp.strength = 1.08 * pow(flux, 0.17) * flux / (flux + 1e-4) * saturate(1.35 - 1.6 * outside / sum.w) * compact * warmth;
		int rank = 0;
		[unroll] for (k = 0; k <= LENS_GAME_LAMPS; k++)
			rank += best[k].strength >= lamp.strength ? 1 : 0;
		[unroll] for (k = LENS_GAME_LAMPS; k >= 0; k--)
		{
			if (k > rank)
				best[k] = best[k - 1 < 0 ? 0 : k - 1];
			else if (k == rank)
				best[k] = lamp;
		}
	}
	LensLamp lamp = best[texel.x];
	float next = best[LENS_GAME_LAMPS].strength;
	lamp.strength *= next > 0 ? smoothstep(0.95 * next, 1.8 * next, lamp.strength) : 1;
	return LensPackLamp(lamp, texel.y);
}

/// Flares while playing, added in the third pass at the resolution of the layers.
float3 LensGameFlares(Texture2D<float4> listTex, float2 uv, LensParams L, LensFrame F)
{
	float gain = L.flareGain * L.flareGain * 4;
	float strongest = listTex.Load(int3(0, 0, 0)).a;
	[branch] if (gain <= 0 || strongest < 0.02)
		return 0;
	float aspect = F.size.x / F.size.y;
	float2 p = (uv - 0.5) * float2(aspect, 1);
	bool isHybrid = L.flareLens > 0 && L.flareVariant > 2.5 && L.flareVariant < 3.5;
	float3 sum = 0;
	[loop] for (int i = 0; i < LENS_GAME_LAMPS; i++)
	{
		LensLamp lamp = LensLoadLamp(listTex, i);
		if (lamp.strength < 0.02)
			break;
		float2 centre = (lamp.position - 0.5) * float2(aspect, 1);
		float power = min(lamp.strength, 1);
		[branch] if (isHybrid)
			sum += LensHybridFlare(p, centre, lamp, lerp(0.25 * power, 1, smoothstep(0.7, 1, lamp.strength / strongest)), L, aspect) * power * lamp.strength / strongest;
		else
		{
			float2 d = abs(p - centre);
			float reach = lerp(0.1, 1.5, L.flareLength);
			float body = 0.045 * exp(-d.x / reach) + 1.1 / (1 + pow(d.x / (0.05 + 0.07 * L.flareLength), 1.6)) * exp(-d.x / (0.8 * reach));
			float2 y = d.y / float2(0.0026 + 0.001 * L.flareThickness, 0.0085);
			sum += LensFlareTint(lamp.color, L) * 3 * body * (exp(-y.x * y.x) + 0.25 * exp(-y.y * y.y)) * 1.5 * pow(power, 1.2);
		}
	}
	return sum * gain;
}

/// The finished layers of the third pass. Flares lie over the foreground like a second, brightening layer.
float4 LensGameWithFlares(float4 front, float3 flares)
{
	float3 glow = LensGameScreen(flares);
	float open = 1 - dot(glow, 1.0 / 3.3);
	return float4(front.rgb * open + glow, 1 - (1 - front.a) * open);
}

/// Step 4 while playing, full resolution. Both layers already hold screen light. The pixels around soften the outline of what is
/// in focus like antialiasing and fill holes of one pixel in the depth. Without a foreground layer nothing in front of the focus
/// plane gives way to the background.
float3 LensGameComposite(float3 sharp, Texture2D<float4> depthTex, Texture2D<float4> nearResult, bool hasNear, Texture2D<float4> farResult,
	SamplerState linearClamp, SamplerState pointClamp, float depthScale, float2 depthOffset, bool isUpscaled, float2 uv, LensParams L, LensFrame F)
{
	float maxPx = LENS_MAX_COC * F.size.y;
	float focus = LensGameFocus(uv, L, F);
	float frontShare = hasNear ? 0.5 : 0;
	float replaced;
	float2 blurs;
	if (isUpscaled)
	{
		float2 depthSize;
		depthTex.GetDimensions(depthSize.x, depthSize.y);
		float2 p = (uv + depthOffset) * depthSize - 0.5;
		float2 f = frac(p);
		float4 px = LensGameCoc(depthTex.Gather(pointClamp, (floor(p) + 1) / depthSize) * depthScale, focus, F) * maxPx;
		blurs = float2(min(min(px.x, px.y), min(px.z, px.w)), max(max(px.x, px.y), max(px.z, px.w)));
		float4 share = saturate(px > 0 ? (px - 0.5) / 1.5 : (-px - 1) * frontShare);
		replaced = dot(share, float4((1 - f.x) * f.y, f.x * f.y, f.x * (1 - f.y), (1 - f.x) * (1 - f.y)));
	}
	else
	{
		float2 half_ = 0.5 / F.size;
		float4 px = LensGameCoc(depthTex.Gather(pointClamp, uv + half_) * depthScale, focus, F) * maxPx;
		float4 others = LensGameCoc(depthTex.Gather(pointClamp, uv - half_) * depthScale, focus, F) * maxPx;
		float4 lowest = min(px, others), highest = max(px, others);
		blurs = float2(min(min(lowest.x, lowest.y), min(lowest.z, lowest.w)), max(max(highest.x, highest.y), max(highest.z, highest.w)));
		px = saturate(px > 0 ? (px - 0.5) / 1.5 : (-px - 1) * frontShare);
		others = saturate(others > 0 ? (others - 0.5) / 1.5 : (-others - 1) * frontShare);
		replaced = dot(px + others, 0.125);
	}
	float4 over = hasNear ? nearResult.SampleLevel(linearClamp, uv, 0) : 0;
	[branch] if (replaced <= 0 && over.a <= 0)
		return sharp;
	float3 color = saturate(sharp);
	color *= color;
	[branch] if (replaced > 0)
	{
		float2 layerSize;
		farResult.GetDimensions(layerSize.x, layerSize.y);
		float4 behind = LensBicubic(farResult, linearClamp, uv, layerSize);
		float2 ratio = blurs / max(behind.a * maxPx, 1e-3);
		replaced = lerp(replaced, saturate((behind.a * maxPx - 0.5) / 1.5), smoothstep(0.5, 0.7, ratio.x) * smoothstep(2, 1.5, ratio.y));
		color = lerp(color, behind.rgb / max(behind.a, 1e-5), behind.a > 0.25 * LENS_IN_FOCUS ? replaced : 0);
	}
	return sqrt(saturate(color * (1 - over.a) + over.rgb));
}

#endif
