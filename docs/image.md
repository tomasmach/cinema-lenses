# The picture: shaders and lenses

State of version 1.8.0, speed of 1.8.2. Five compiled shaders of the game, replaced by the mod, draw the picture. `mod/lenses.lua.in` only sends them a few numbers.

Where a statement comes from:
- **game**: seen or measured in the running game (Linux, Proton, Radeon RX 6800 XT, 3440x1440),
- **harness**: from `shaders/harness` without the game,
- **code**: only read in shaders or in the disassembly.

HDR was never seen. The mod is tried on Windows with an NVIDIA card at 21:9.

## The replaced shaders

| Shader (effect@entry) | What the mod does in it |
|---|---|
| `depthoffield@DownscaleDofPS` | Splits the picture into front and back layers at half resolution, computes the blur radius, finds lamps, autofocuses. The only one that gets the third flare number. |
| `depthoffield@TileMinCoCPS` | Shrinks the map of the largest blur. Knows our frame by `LENS_TILE_MARK`. |
| `depthoffield@DofPS` | Runs twice: gathers light into the shape of the aperture, then (`_RT_SAMPLE0`) smooths and prepares the lamp list, glow and halation. |
| `depthoffield@CompositeDofPS` | Joins sharp picture, back and front and draws all the glass: barrel, aberration, halation, vignette, flares, focus bracket. |
| `posteffectsgame@UberGamePostProcessPS` | Only windows, colour profile and split tone. |

- Depth of field runs on the finished picture (0 to 1 after the film curve). Pass order, resolution, formats, textures and constants are fixed by the engine and a pass cannot be added.
- Our code is behind a condition everywhere (`LensIsActive`, `LensScreenIsActive`). With the lens off the picture is bit-identical (harness).
- The glass is in `CompositeDofPS` and not in the last pass, because RainLightingFix makes the game drop our shaders from `posteffectsgame`. Put new things into `depthoffield` if you can.
- Every shader has 32 variants, 160 in total, chosen by `_RT_SAMPLE0` to `_RT_SAMPLE4` (front, back, second run, upscaler, vsync). A variant missing in the pak is compiled from the original source on the player's PC and the mod silently does not run in it. So the game build uses all flags.

## Sources and what gen.py makes

| File | Content |
|---|---|
| `shaders/lens_core.hlsli` | the whole computation; edit anything except between `// <pack>` and `// </pack>` |
| `shaders/engine/DepthOfField.cfx`, `PostEffectsGame.cfx` | 1.5.6 sources with our entries |
| `shaders/presets_src.json` | values of the lenses |
| `shaders/chains.py` | ghosts: 26 elements (`POOL`) and 8 sets (`CHAINS`) |
| `shaders/looks.py` | ten colour profiles and the ends of the split tone, also in numpy |
| `shaders/gen.py` | slider ranges, number packing, flare looks (`LOOKS`), values at 200 and 300 % (`STRONG`, `EXTREME`) |

`gen.py` writes the `<pack>` part, its copy `shaders/engine/LensCore.cfi`, `lens_pack.lua`, `presets.json` and `CONTROLS.md`. Do not edit those by hand. In a merge solve the conflict in `gen.py` and the rest of `lens_core.hlsli`, then generate again.

`shaders/build.sh harness` uses native DXC. `shaders/build.sh game` uses the game's compiler through Wine and writes `shaders/out_game`; only that goes into a release. Pak formats and dialect traps are in `toolchain/README.md`. The two most common: `#if NAME` is true even for zero, and `min16float` compiles as `float`.

**The shader pak and `lens_pack.lua` are a pair.** One packs the numbers, the other unpacks them. A change of steps, order or lenses shifts the rest, and an old file with a new one gives random values. `tools/release_game.py` refuses a release when the digest from `tools/sources.py` differs from `out_game/sources.txt`, and `M.ShaderProblem` tells the player to run the installer.

## How values reach the shader

Only a few parameters are neither smoothed nor rounded by the engine. Each carries several values in a mixed-radix number.

| Number | Sent in | Read from | Content in a photo |
|---|---|---|---|
| A | `Dof_BlurAmount` | `vDofParamsFocus1.w` (doubled) | aperture shape, squeeze, lens, main streak, halation, flare look; exponent: flashlight x |
| P3 | `Dof_FocusLimit` minus `Dof_FocusMax` | `1 / vDofParamsFocus0.x` | bokeh highlights, barrel, flare intensity, flare shift x |
| q | `Dof_FocusLimit` times 2048 | `vDofParamsFocus0` | swirl, disc edge, quality (5 kinds), blur strength (240 steps) |
| r | `Dof_FocusMin` | `vDofParamsFocus0.w` times `Focus1.w` | focus, aperture, streak softness; exponent: flashlight y |
| first | `r_dofMinZ` | `vDofParamsFocus1.x` | aberration, vignette, bracket, ghost strength, sensitivity, set; exponent: variation and sharpness |
| second | `r_dofMinZScale` | `vDofParamsFocus1.y` | length, side streaks, glow, flashlight, shift y; exponent: colour, ghost size |
| third | `r_dofMinZBlendMult` | `vDofParamsFocus1.z`, first pass only | rotation, flashlight colour, exposure, contrast, white balance; exponent: thickness, ghost blur |

- First to third are large floats (2^23 + code) times 2^(7 + exponent), so the few units the engine adds round away.
- The engine overwrites the third number with 49 and 9 in later passes. The first pass stores it in a texel (`LensPackThird`, `LensStoredThird`). The harness once hid this trap. Streaks turned by 90 degrees confirm it in the game.
- In running scenes all numbers are whole and `r_dofMinZ` carries `Lens.screen` (4096 and more). A photo uses it too when the game does not return the large float exactly.
- The lowest step of blur strength means completely sharp, corners included (`LENS_NO_BLUR`).
- The aperture part of r must start at one. With zero the game did not ask for the front layer and at T1.3 a nose and a visor vanished (fixed in 1.3.0).
- Each window is three whole numbers under 2^24. Windows 1 and 2 go directly in `VisualArtifacts_*`. Windows 3 and 4 use values so small that the original shader would not show them (`Lens.tinyCode`); window 4 also a negative `FilterArtifacts_GrainTile` (`Lens.tileCode`) and `VisualArtifacts_Interlacing` (`Lens.switchCode`), which starts the whole pass.
- The colour profile goes in `clr_VisualArtifacts_ColorTint` as 1 + n / 2^20. `UberPostParams4` and `UberPostParams5` cannot be used, the game fills them with noise and zeros (code).

### Adding a row, a step or a lens

`gen.py` checks the limits with `assert` and prints the counts. In 1.8.0:

| Number | Used | Limit |
|---|---|---|
| third | 8,265,060 (98.5 %) | 2^23 |
| q | 3,001,200 (95.4 %) | 3 times 2^20 |
| second | 7,973,721 (95.1 %) | 2^23 |
| A in a photo | 7,747,488 (92.4 %) | 2^23 |
| first | 7,671,510 (91.5 %) | 2^23 |
| r in a photo | 1,423,670 (67.9 %) | 2^21 - 64 |
| P3 in a photo | 658,666 (62.8 %) | 2^20 |

- **A seventh lens does not fit into A** (9,038,736). Cutting `iris` from 8 to 7 values (the eighth is unused) gives 7,908,894. Computed, not built. A seventh flare look wants the same space, only one of them fits.
- A ninth ghost set, another flashlight colour or a sixth quality needs a coarser slider elsewhere. P3 and r have room.
- Add a new lens at the end of `presets_src.json`, in the middle it renumbers the others. Add it to `NAMES` and `GLASS` in `tools/buildgame.py` too.
- A new colour profile is cheap: a row in `looks.py` and a name in `GRADES` in `tools/buildgame.py`.
- A new slider also needs a free variable for its menu row (`CV` or `FX` in `tools/buildgame.py`).
- After every packing change run `codes_check.py`, it compares Lua, Python and the shader.

## Shader cache

The game prefers shaders it compiled itself into Saved Games over paks (`docs/game.md`, also for RainLightingFix). Two failed ways around deleting that cache:

- Own shader names with our own `depthoffield.cfxb`. Not used from `IPL_ShadersBin`, because `ShadersBin.pak` has the same file and opens later. A `pak.cfg` line after `shadersbin.pak` might work, but that edits a game file again. (game)
- Another source number for the whole effect, in 1.2.3. The shaders were not used at all. `lookupdata.bin` has a second list of numbers per effect that was not changed. (game, the cause is a guess)

## Order of the steps

In a photo with a lens (code: `LensThroughGlass`, `LensComposite`, `LensWindows`):

1. The game: exposure and saturation, film curve, grain, white balance and contrast.
2. Estimate of the light from the finished picture (`LensFromDisplay`), split into layers, gathering and smoothing.
3. For every aberration sample: barrel, sharp picture, back, edge, front, glass glow.
4. Red, green and blue joined (aberration).
5. Film halation.
6. Warmth and veil of the lens (`LensGrade`).
7. Vignette through the film curve of the game (`LensDim`) and a step of noise against banding.
8. Flares, so the vignette does not darken them, and the focus bracket.
9. Last pass: windows 1 to 4, colour profile with split tone, window outlines.

The profile is last on purpose and colours flares and grain too. Without a lens the game draws vignette and aberration after the profile (measured in the game).

Qualities are in the field `moving` of q: 0 photo, 1 moving photo, 2 running scene ("game" in code), 3 and 4 frozen scene. A running scene has only blur and vignette. A frozen scene uses the same cheap picture until the player turns something else on (`M.NeedsPhotoGlass`), so that F3 changes nothing.

## Lenses and where their numbers come from

All values are in `shaders/CONTROLS.md`. Slider 0 means no effect, 100 the lens itself, 200 the same strong effect for every lens, 300 an extreme (only squeeze and swirl). Blur intensity is linear up to 100, and 200 is four times the real glass.

### DZOFilm Arcana 32, 45 and 75 mm

The most important lenses of the mod. Measured from public test videos of the real ones:

| Property | 32 mm | 45 mm | 75 mm | Confidence |
|---|---|---|---|---|
| disc height to width | 1.89 | 1.97 | 1.84 to 1.9 | high, 75 medium |
| horizontal compression to the edges | 0.214 | 0.084 | about 0.03 (maker's angles only) | high, 75 low |
| bend of vertical lines | 0.244 | 0 | up to 0.01 | high |
| bend of horizontal lines | 0.185 | 0.06 | up to 0.01 | high to medium |

- **From the maker:** T2.1 to T16, 14 blades, 1.5x anamorphic, image circle 43.3 mm, horizontal angles 97, 70 and 42.6 degrees. A disc ratio near 2 and a 1.5x squeeze are two different things.
- **Measured disc:** round towards the centre of the picture and cut on the outer side, by a round front aperture (`frontRadius`, `frontAspect`, `frontMoveX`, `frontMoveY`). Stopped down the oval stays and the cut goes. Flat area, no onion rings, a hair-thin brighter rim.
- **Derived:** the vignette from the cut of the discs, flipped front discs from optics.
- **Guessed:** fringe colour, uneven light in a disc (`discLean`), field curvature, `squeezeEdge`.
- **Different on purpose:** aberration. The real Arcana has almost none, at 100 it is visible here.
- **Missing:** focus breathing (5.8 % at 32 mm, 3.2 % at 45 mm).
- The measured flare dashes and lines (`LENS_HYBRID_*`) draw only in the running-scene quality, which gets no flares from the script in 1.8.0. Photos have the organic streaks below, with an amber end and a teal glow on white light from the Arcana (`LensArcanaShare`).

### Helios 44-2 58 mm

From literature: f/2, 8 blades, swirl from mechanical clipping, soft edges. The values are estimates from photos. The fine rings in discs (`discRings` 0.16) have no source. The vignette goes quickly when stopped down, as in published tests.

### Petzval 85 mm

Modelled on the Lomography Petzval 85 mm f/2.2, from published photos and ray tracing of a Petzval patent (US 2,500,046) scaled to 85 mm; the maker has not published the design. Pincushion 0.8 % (`distortH` negative). The corner loss of 2.69 stops is from a test.

Disc width to height at T2.3 is 0.78 / 0.74 / 0.63 / 0.56 against 0.77 / 0.73 / 0.64 / 0.57 in photos (harness). Discs flatten into a circle towards the edge (`astigmatism`), small ones have a bright rim towards the centre, sharp detail has a soft glow (`softness`).

Different from the real one: the disc rim is softer and thicker, because the layer has half resolution, and large discs near the edge have a weaker rim. Swirl at 200 turns leaves into lines rather than larger discs. The 58 mm and cine versions were not measured.

### DZOFilm X-Tract 18-28 mm T8 (macro probe)

From the maker: T8 to T45, 10 blades, almost no distortion at 24 mm, 70.7 % of the light in the corner, closest focus 6 mm from the glass. Guessed: blade curvature 0.75, softer disc edge, weak clipping, aberration 0.06. The menu ends at T16. No flares of its own; they show after choosing a look, a colour or the flashlight, as with Helios and Petzval.

`nearest` is 0.01 m and `blurScale` 0.1, because it focuses in centimetres. A running dialogue is almost sharp with it, which is right.

Remus, Mercury, Signature and Trioplan were removed on purpose, do not bring them back. The harness still names them in places.

## Depth of field

The blur radius is the focal length squared over (aperture times 24 mm), in the shader over the focus distance. The limit is `LENS_MAX_COC`, 8 % of the picture height. Blur up to about 2.5 pixels is drawn by `LensRimAt` at full resolution, more by the half-resolution layers.

The game gives only a clipped picture, so the real brightness of lamps is unknown. `LensFromDisplay` estimates it and `LensBoostAt` gives small lights out of focus the lost brightness (the slider for bokeh highlights). Most bugs with leaves and candles came from here, not from the disc shape.

In running scenes the strength follows the blur of the game (`M.ShotBlur`): 0.12, 0.4 or 1 (`M.sceneShare`), dark corners 0.4, 0.4 and 0.7 of the photo. Things in front of the focus plane are not blurred up to 4 m and get 60 % from 7 m (`LensGameFront`).

### Known weaknesses

- **Leaves against the sky.** Gaps in a crown used to break into sharp bright dots, because the boost made lamps out of sky. Now sky and what covers it mix as the screen shows (`LensBackdrop`, `LensWithSky`) and crowns hold together (harness and game). Left: an orange sunset is hard to tell from a flame and stays dotted, Petzval has veins on leaves.
- **Flicker of a still picture.** The upscaler shifts depth by a fraction of a pixel every frame and a leaf alternates with sky. `LensSteadied` and averaging cut it from 1.47 to 0.16 % of pixels in a photo (harness), the game itself has 0.15 %. The guard against white leaf outlines brought back flicker of very fine leaves with 2 to 5 pixels of blur (synthetic scene, up to 10 %). A better fix has to tell a solid leaf from fine ones.
- **Hair, wires, blades of grass.** A line thinner than a pixel is missing or jumps in depth. `LensThinLine` and `LensRimAt` help; hair ends and dense grass in the wind still flicker a little. Thin metal rings against a bright window have steps with the upscaler.
- **Torches and flames.** A flame writes no depth and would get the blur of the wall behind. `LensFlame` gives the flame of a blurred candle the blur of that candle. `LensSharpFlame` keeps a sharp flame on a sharp torch, only in a photo: in a running scene the search nearly doubled the cost. A flame in front of an equally bright window is not recognised.
- **False flames.** `LensSharpFlame` once took onions beside a lit forehead for a torch and left sharp orange scraps at the head; lit plaster, straw and flowers did the same before. The rule now wants an orange rim, surroundings that are not bright, plus darkness or a white-hot core, depth behind the flame at least 1.3 times the focus, and something warm and sharp under it. The onion fix is checked only in the harness. Left: lit leaves with the Arcana 32 and twigs around a low sun. After every change of the rule go through all captured scenes, lenses and exposures with and without it; `torch2.py` covers only drawn torches.
- **Transparent things.** One depth per pixel. What does not write it gets the blur of what is behind. Only flames are solved.
- **Onion rings in discs.** The Arcana must not have them. Rings and patterns are usually a sampling bug: angle and radius from the same number sequence give a spiral and double lines.
- **Missing front layer.** If the game does not ask for it, the front stays sharp (`LensNearTrust`), without holes but also without glow, halation and flares.
- **Dots on twigs.** Helios at T1.3 makes small white dots on strongly blurred twigs against the sky. Cause not found.

## Swirl, squeeze, barrel, aberration, vignette

- **Swirl.** Up to 100 clips discs as the lens does, above it stretches them along a circle around the centre and enlarges them (`LensTwistAt`, `LENS_TWISTED`). Stretch at 100 / 200 / 300: Arcana 45 1.25 / 1.83 / 2.28, Helios 1.45 / 1.96 / 2.38. Only shrinking the discs looked like weaker blur.
- **Squeeze.** Narrows the disc, above 2.85 also makes it taller (`LENS_SQUEEZE_GROWS`), so that more does not mean less blur. Maximum 4 at 300.
- **Barrel.** Positive is barrel, negative pincushion. The picture is drawn from a wider shot: `Lens.fovScale` for the Arcana 32 is 1.24 at 16:9 and 1.38 at 21:9, at 200 it is 1.39 and 1.58 for all. Lines bend up to 2.4:1, other faults slow down beyond 16:9. The centre is enlarged, so slightly softer.
- **Aberration.** Overlapping bands of red, green and blue, not three sharp copies. Grows almost with the cube of the distance from the centre and loses colour beside white in the sun (`LENS_FRINGE_BY_DAY`). At 200 it is 0.8 for all.
- **Vignette.** In a 16:9 corner wide open about: Arcana 32 / 45 / 75 1.15 / 1.1 / 0.7 stops, Helios 1.5, Petzval 2.6 by formula, X-Tract 0.5, slider 200 about 3.3. Stopping down reduces it by lens. Vignette and aberration of the game are 0 in a photo with a lens (`M.DriveGame`), or they would add up.

## Halation and glass glow

One slider, two things. Glass glow (`LensGlow`) lifts shadows around strong lights by the lens value `glow`. Film halation (`LensFilmHalation`) lets every bright area spill warm red over an edge into darker surroundings, in the whole picture, and grows with the square of the slider. A photo starts at 0, without both.

The light for halation hides in the lowest bits of the back layer (`LensFilmStore`), so the layer must be a 16-bit float and must not be converted on the way.

Failed: halation only around lamps (3 levels of 255, rejected), and 48 fixed samples, which printed a honeycomb of dots around small lights.

## Flares, looks and ghost sets

In a photo `LensFlareElements` draws streaks, ghosts, a star and a veil for every lamp it finds. The flashlight outside the picture is an artificial lamp the player places.

- **Finding lamps.** `LensSel*` looks for blown-out spots in an overlapping coarse grid, `LensFindSun` and `LensFindHiddenSun` for the sun. All limits are smooth, a hard threshold flickers. The leading lamp gets streaks, weaker ones only glow.
- **Storage in the picture.** Lamp list, focus distance, third number, glow grid and light beyond the edge are in the top two rows of the front layer. Adding something there breaks the others. Free columns depend on the resolution.
- **Looks** (`LOOKS`): by the lens, subtle Arcana, warm candles, old glass, Star Trek, Sci-fi blue. The number is the order in the menu and in code.
- **Sets** (`CHAINS`): clean, classic, crescents, stars, dashes, cluster, old glass, modest.
- **Colour.** Cold light goes along a streak from white through muted cyan to grey and warm, amber to orange-red (`LensStreakDrift`). Approved, leave it alone.
- **False flares by day.** Lower exposure once turned a white wall into a lamp. Now the script sends exposure, contrast and white balance, and `LensPlain` undoes them before the search. Saturation cannot be read: at 0.5 and less the sun flare dies, and also at white balance from +0.75. Five day scenes in the harness have no flare from -4 to +5 EV.
- **Left:** a sun behind leaves or a post still jumps, very close candles merge, Star Trek on a chandelier is overloaded.

## Windows, colour profiles and split tone

- Windows (`LensWindows`) work in light before the film curve: balance, saturation, exposure, contrast, then back. Bright areas take half the strength. Safe up to +2 EV; at +3 EV a warm wall by a lamp blows out, at -3 EV an almost white sky goes grey. All four tried in the game.
- Profiles (`LensColourLook`) work in OKLab with our own formulas. A cold tint weakens on skin (`guard`), except in Day for night. The game matches `looks.py` within 0.1 to 0.2 levels of 255, so tune a look in Python on a screenshot first. Without a profile and with split tone 0 not a bit changes (harness).
- The colour table of the engine was not used: it applies before grain, contrast and depth of field, would change the search for lamps, and has only 16 steps per colour.
- Day for night is for day shots, almost black in a dark hall. Warm film by candlelight is close to no profile. Not tuned for HDR.

## The harness

`shaders/harness/engine_run.py` runs the HLSL from the build through `wgpu` on the graphics card, with the same passes and float arithmetic as the game. Input: captured scenes with real depth, `A11_depth`, `B04_stable`, `B08_flowers`, `B12_candle`, `B22_pair` (1920x1080), `TREE`, `TREE2` (3440x1440), and synthetic ones. It proves that two builds are bit-identical, packing, disc shapes, flicker with shifted depth, no NaN, and cost ratios.

| Script | Use |
|---|---|
| `codes_check.py`, `carrier_check.py`, `window_check.py` | number packing, windows |
| `compare.py`, `check_play.py`, `check_look.py` | difference to a released version: photo and running scene |
| `look_check.py` | profiles, zero state, banding, cost |
| `check_nan.py`, `check_missing.py` | invalid values, missing front layer |
| `measure.py` with `truth.py` | comparison with a slow correct lens, mainly leaves |
| `verify.py`, `blink.py`, `check_flicker.py` | flicker of a still and a moving picture |
| `torch2.py` | the sharp flame of a torch and what must not pass for one |
| `exposure.py`, `sel_approach.py` | false flares with exposure and colour, walking to a lamp |
| `flares_sheet.py`, `ghosts_sheet.py`, `windows.py` | overviews of flares, ghosts and windows |
| `check_swirl.py`, `check_sheet.py`, `petz.py` | disc shape by slider and lens |
| `check_cost.py` | milliseconds per pass, alternating runs |
| `speed.py` | the same with `--direct` as in the game, plus the difference to a released version and a crop of the worst place |

Run them through `shaders/harness/run.sh`. They compare with the release built by `shaders/baseline.sh v1.8.0`. Scenes, compilers and released builds are in `CINEMA_LENSES_DATA` (see `tools/place.py`). The search for false flames over all scenes and the measuring of Petzval discs were one-off scripts that are not in the repository.

What it does not show:
- antialiasing and upscaler of the game, movement, the colour table, the real menu, NVIDIA and HDR,
- anything right at the camera; and the depth of the flowers is off by 1 to 2 pixels,
- which parameters the engine overwrites on the way. That is how the third flare number slipped through.

White leaf outlines and sharp scraps of wall at a head passed the harness and were found only in game screenshots. Always look at the game in full resolution too.

## Cost

Frames per second in the game, 3440x1440, RX 6800 XT. With the lens off the mod costs nothing measurable: play 69 and a photo without a lens 70, the same in 1.7.0 and 1.8.0.

1.8.2 against 1.8.1 (2 January 2027, by day, a person in front of a wall, alternating, median of twelve old and four final rounds, the game alone 14.4 ms):

| | 1.8.1 | 1.8.2 | cost of the mod |
|---|---|---|---|
| photo, Arcana 45 | 25.6 | 39.8 | 24.7 to 10.6 ms, 57 % less |
| same, flares and halation | 22.1 | 33.9 | 30.9 to 14.9 ms, 52 % less |
| frozen picture after F3 | 36.8 | 43.1 | 12.7 to 8.6 ms, 32 % less |

Rounds of the old version differ by up to 20 %. In play the idle mod costs 0.04 ms. In the harness (1.7.0) halation at 100 adds about 3.9 ms, a window 0.1 to 0.2 ms, a profile 0.16 to 0.25 ms. A running dialogue, the probe and Windows were not measured.

A 1.8.2 photo is no longer bit-identical to 1.8.1, which was accepted for the speed as long as nobody sees it. In the default photo at most 0.07 % of pixels change by more than 8 levels of 255, mostly on edges, and side-by-side crops of the worst places look the same. The user has not judged it yet. Jitter of a still picture (`blink.py base,next photo`) fell from 0.099 to 0.077 % of pixels. Profiles and windows are bit-identical.

What made it faster:
- **Gathering in rounds.** A large kernel takes four to five rounds and stops when the mean settles (`LENS_SETTLED`) or the surroundings are flat. Sixteen samples near the centre must always be in the first round, or light is lost beside sharp things.
- **Quads.** The card draws 2x2 blocks. Where blur is large and equal, four pixels share one kernel and sum it with `ddx_fine` (`LensQuadSum`). The whole block must decide alike. Halation and daylight are shared the same way.
- **Kind of surroundings** (`LensKindOf`): where everything is sharp, blurred, or soft without an edge, `LensComposite` does not run.
- **Edges:** colours of both sides are looked up once from the middle sample (`LensRimSplit`), flat areas take a shortcut. Its strength must come from the range of the surroundings, from a single pixel leaves trembled.
- **Fewer samples where it does not show:** Arcanas from medium blur 1.1 instead of 1.8 per pixel (`LensTaps`), the back behind an edge 160 instead of 640 and more (`LensWithBehind`). The front keeps 520, the first pass and the smoothing expect the same number.
- **Wasted work:** the sun search in a dark picture, lamps and glow with flares and halation off, film light in texels nobody reads.

How to measure: `shaders/harness/run.sh --direct speed.py NAME=FOLDER` gives milliseconds and the picture difference, with `--flares`, `--scene`, `--moving`. Without `--direct` wgpu compiles the shaders and the composite lies: 314 registers where the driver alone takes 180. The real saving in the game was always larger. Write halation as `flare=dict(halation=0)`, a bare `halation=0` is ignored.

What did not help or hurt the picture:
- reading four gather samples at once (30 % slower), rotating the direction instead of `sincos`, a nested loop of rounds instead of a flat one,
- shortcuts inside and outside the disc in `LensPupil`, a shorter search of the surroundings for one sample,
- three aberration samples instead of five: one percent less in the game, but 13 % of leaf pixels change in a frozen scene,
- filling behind the front from 16 directions instead of 24 (`LensFillHidden`): rays at a blurred head in front of a bright wall,
- one shared filter for soft areas and aberration, a fixed limit of 400 samples: visibly different edges and close flowers,
- fewer samples for the whole gathering: visible, mostly on discs with a strong rim.

Large arrays in the photo code overflowed the registers and slowed running scenes too, it is one shader. Keep the scene branch apart with `[branch]` and measure both qualities after a bigger change (`check_cost.py`, switch `--game`).

## Tried, do not repeat without a new idea

- Glass in the last pass. Does not run next to RainLightingFix.
- Boosting light in gaps between leaves or mixing sky as pure light. Crowns tear apart.
- Deciding by the depth of a single pixel (sharp, blurred, flame). Flickers with the upscaler.
- Finding the foot of a flame by following brightness down. Tears lit straw, leaves copies around small torches.
- Searching for a sharp flame in a running scene. 2.4 to 4.4 ms.
- The front at full resolution instead of a layer. Double outlines.
- "By day only the sun counts" without an exception for fire. A close lamp loses its flare.
- Dividing all lamps by the strongest. The whole picture flashes when the leading lamp changes.
- Closed rings in a row and a straight tube as the main streak. Looks drawn.
- Aberration from three shifted copies. Looks like 3D glasses.
- Darkening corners by plain multiplication. Greys colours and bands the sky.

## Approved look

**Approved, keep unchanged at slider 100 and prove it by comparing builds:** the Arcanas, bokeh, flares of candles, torches and the sun, the reworked cold flares, squeeze and swirl up to 300, trees since 1.5.3.

**Rejected:** strong aberration by default, above all by day; a flare as one thin line and futuristic cold flares; halation only around lamps (wanted: the whole photo, 0 nothing, 100 subtle, 200 clear). More in `docs/behaviour.md`.

**For changes:** new effects start off or subtle, extremes belong to the end of a slider. A property of the real glass goes before an effect, aberration is the exception. No technical options in the menu and nothing in it twice.
