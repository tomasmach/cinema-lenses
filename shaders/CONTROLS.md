| control | range | step | default | 200 % | 300 % | meaning |
|---|---|---|---|---|---|---|
| `shape` | 0 to 3 | 1 | 0 |  |  | 0 aperture, 1 five-point star, 2 four-point star, 3 heart |
| `blades` | 3 to 18 | 1 | 14 |  |  | number of blades (matters with curvature under 1) |
| `curvature` | 0 to 1 | 0.125 | 1 |  |  | curvature of the blades; 1 = circle |
| `rotation` | 0 to 0.917 | 0.0833 | 0 |  |  | rotation of the aperture, part of one blade |
| `squeeze` | 1 to 4 | 0.05 | 1 | 2.85 | 4 | height to width of a disc |
| `swirl` | 0 to 3 | 0.05 | 0 | 2.25 | 3 | clipping of the pupil towards the edge; above the value of the lens stretching along a circle |
| `edge` | -1 to 1 | 0.05 | 0 |  |  | -1 creamy, 0 flat, 1 bubble |
| `highlight` | 0 to 1 | 0.0625 | 0.5 |  |  | boost of blurred highlights |
| `flareColor` | 0 to 27 | 1 | 1 |  |  | 0 by the source, 1 blue, 2 amber, 3-26 hue in steps of 15 degrees, 27 by the look |
| `flareVariant` | 0 to 4 | 1 | 0 |  |  | 0 thin line, 1 wide and soft, 2 double, 3 with ghosts (Arcanas: their own hybrid flare), 4 with a stretched ghost |
| `flareGain` | lens table only | | 0 | 1 |  | strength of the flare at 100 % |
| `flareLength` | lens table only | | 0.5 | 1 |  | length of the streak at 100 % |
| `clipShape` | lens table only | | 0 |  |  | 0 cat's eye, 1 drop with a straight cut |
| `fringe` | lens table only | | 0.2 |  |  | colour fringe of the discs |
| `fieldCurve` | lens table only | | 0.2 |  |  | curvature of the focus plane |
| `flareThreshold` | lens table only | | 1.5 |  |  | brightness threshold of a source in EV |
| `flareThickness` | lens table only | | 0.2 |  |  | thickness of the line |
| `distortH` | lens table only | | 0 | 0.3 |  | horizontal distortion, + barrel |
| `distortV` | lens table only | | 0 | 0.42 |  | vertical distortion, + barrel |
| `bowV` | lens table only | | 1 | 2.2 |  | how much horizontal distortion also acts along the height (bend of vertical lines) |
| `stretchV` | lens table only | | 1 | 0 |  | how much vertical distortion also acts along the height (stretch at top and bottom) |
| `frontRadius` | lens table only | | 0 |  |  | front aperture, radius in disc heights; 0 = swirl model |
| `frontAspect` | lens table only | | 1 |  |  | front aperture, width to height |
| `frontMoveX` | lens table only | | 0 |  |  | shift of the front aperture per picture height, horizontal |
| `frontMoveY` | lens table only | | 0 |  |  | shift of the front aperture per picture height, vertical |
| `fullStop` | lens table only | | 1.3 |  |  | full aperture, T number |
| `flareLens` | lens table only | | 0 |  |  | own flare of variant 3: 0 none, 1 Arcana 32, 2 Arcana 45, 3 Arcana 75 |
| `chroma` | lens table only | | 0 | 0.8 |  | lateral chromatic aberration |
| `chromaAxis` | lens table only | | 0 |  |  | 0 radial, 1 horizontal only |
| `edgeSoft` | lens table only | | 0 |  |  | softness of the edges |
| `vignette` | lens table only | | 0 | 1.17 |  | vignette |
| `vignetteOpen` | lens table only | | 2 |  |  | T from which stopping down reduces the vignette |
| `vignetteStops` | lens table only | | 3 |  |  | stops after which the vignette falls no further |
| `vignetteRest` | lens table only | | 0.4 |  |  | part of the vignette left when stopped down |
| `veil` | lens table only | | 0 |  |  | veil, lowers contrast |
| `warmth` | lens table only | | 0 |  |  | warmth of the lights, negative = colder |
| `discRim` | lens table only | | 0 |  |  | thin brighter rim of the discs |
| `discRings` | lens table only | | 0 |  |  | onion rings inside the discs |
| `discLean` | lens table only | | 0 |  |  | uneven light of discs away from the centre |
| `squeezeEdge` | lens table only | | 0 |  |  | how much discs narrow at the side of a 16:9 picture, share of squeeze above 1 |
| `glow` | lens table only | | 0.5 |  |  | glow of the glass around strong lights, 1 = old glass without modern coating |
| `astigmatism` | lens table only | | 0 |  |  | discs behind the focus flatten along a circle towards the edge, discs in front along rays; 0 = fixed stretch |
| `softness` | lens table only | | 0 |  |  | softness and fine glow of sharp detail wide open |
| `imageCircle` | lens table only | | 0 |  |  | how far the measured vignette reaches, squared distance from the centre, 1 = corner of 16:9; beyond it the picture hardly darkens and discs of an astigmatic lens narrow no further; 0 = no limit |
| `nearest` | lens table only | | 0.2 |  |  | closest focus in metres |
| `blurScale` | lens table only | | 1 |  |  | smallest step of the blur size against the other lenses; the probe has a small lens and focuses in centimetres |

| flare slider | range | step | default | meaning |
|---|---|---|---|---|
| `flareGain`, `flareLength` | 0 to 200 | 10 | 100 | strength and length, 100 = by the lens and the look |
| `softness` | 0 to 100 | 5 | 50 | blur of the streaks, 50 = by the look |
| `sensitivity` | 0 to 100 | 10 | 50 | sensitivity to lights, 50 = by the look, 20 points = one EV |
| `streak` | 0 to 200 | 10 | 100 | main streak, 100 = by the look, 0 = off |
| `streakSize` | 0 to 200 | 25 | 100 | thickness of the streaks, 0 = 0.4 times, 200 = 2.5 times, equally bright |
| `side` | 0 to 200 | 10 | 100 | side streaks, 100 = by the look, 0 = off |
| `ghosts` | 0 to 200 | 10 | 100 | ghosts, 100 = by the look, 0 = off |
| `ghostSet` | 0 to 8 | 1 | 0 | ghost set, 0 = by the look, 1 to 8 chains from CHAINS |
| `variation` | 0 to 200 | 25 | 100 | variety of the ghosts, 0 = only discs and rings, 100 = as the set is designed, 200 = wild |
| `ghostSize` | 0 to 200 | 25 | 100 | size of the ghosts, 0 = half, 200 = double |
| `ghostSharp` | 0 to 100 | 12.5 | 50 | sharpness of the ghosts, 50 = by the look, 0 = no outline |
| `ghostBlur` | 0 to 100 | 12.5 | 0 | blur of the ghosts, 0 = by the look, 100 = completely blurred |
| `glow` | 0 to 200 | 10 | 100 | veil and glow, 100 = by the look, 0 = off |
| `halation` | 0 to 200 | 10 | 100 | halation, 100 = as the lens has it, 0 = off, 200 = strong, the same for every lens |
| `torch` | 0 to 200 | 10 | 0 | flashlight outside the picture, 0 = off |
| `torchX` | -150 to 150 | 5 | -112 | flashlight horizontally, 100 = right edge |
| `torchY` | -150 to 150 | 5 | -45 | flashlight vertically, 100 = bottom edge |
| `flareX` | -100 to 100 | 5 | 0 | shift of streaks and ghosts from the light horizontally, 100 = half the picture width |
| `flareY` | -100 to 100 | 5 | 0 | shift of streaks and ghosts from the light vertically, 100 = half the picture height, + down |
| `streakTurn` | -90 to 90 | 5 | 0 | rotation of the streaks in degrees clockwise, 90 = vertical |
| `torchTint` | 0 to 8 | 1 | 0 | colour of the flashlight: 0 by the look, 1 white, 2 warm, 3 candle, 4 blue, 5 cyan, 6 green, 7 purple, 8 red |

| flare look | lens | arcana | candles | oldglass | startrek | scifi |
|---|---|---|---|---|---|---|
| `gain` | 100 | 70 | 100 | 100 | 130 | 130 |
| `length` | 100 | 80 | 60 | 50 | 150 | 200 |
| `softness` | 50 | 45 | 75 | 90 | 50 | 10 |
| `sensitivity` | 50 | 50 | 65 | 55 | 60 | 55 |
| `streak` | 100 | 70 | 45 | 35 | 120 | 170 |
| `side` | 100 | 50 | 30 | 40 | 170 | 110 |
| `ghosts` | 100 | 70 | 110 | 170 | 90 | 50 |
| `glow` | 100 | 60 | 140 | 180 | 110 | 50 |
| `ghostShift` | 0 | 0 | 0 | 25 | 0 | -25 |
| `ghostSet` | 2 | 1 | 8 | 7 | 6 | 5 |
| `ghostSharp` | 50 | 55 | 45 | 40 | 50 | 80 |
| `ghostBlur` | 0 | 0 | 25 | 40 | 0 | 0 |
| `torch` | 0 | 0 | 0 | 80 | 90 | 0 |
| `torchX` | -112 | -112 | -112 | 115 | -112 | -112 |
| `torchY` | -45 | -45 | -45 | -80 | -45 | -45 |
| `share` | 0 | 0 | 0.5 | 0.4 | 0.85 | 0.95 |
| `coating` | (1, 1, 1) | (1, 1, 1) | (1, 0.46, 0.1) | (1, 0.68, 0.3) | (0.1, 0.3, 1) | (0.08, 0.62, 1) |
| `accent` | (0.35, 0.9, 1) | (0.35, 0.9, 1) | (1, 0.6, 0.35) | (0.6, 1, 0.7) | (1, 0.45, 0.8) | (0.4, 0.6, 1) |
| `torchColor` | (1, 1, 1) | (1, 1, 1) | (1, 1, 1) | (1, 0.78, 0.45) | (1, 1, 1) | (1, 1, 1) |

| control | DZOFilm Arcana 32mm | DZOFilm Arcana 45mm | DZOFilm Arcana 75mm | Helios 44-2 58mm | Petzval 85mm | DZOFilm X-Tract 18-28mm T8 Probe |
|---|---|---|---|---|---|---|
| `shape` | 0 | 0 | 0 | 0 | 0 | 0 |
| `blades` | 14 | 14 | 14 | 8 | 16 | 10 |
| `curvature` | 1 | 1 | 1 | 1 | 1 | 0.75 |
| `rotation` | 0 | 0 | 0 | 0 | 0 | 0 |
| `squeeze` | 1.9 | 1.95 | 1.9 | 1 | 1 | 1 |
| `swirl` | 1 | 1 | 1 | 1 | 1.2 | 0.25 |
| `edge` | 0 | 0 | 0 | 0.45 | 0.5 | -0.2 |
| `highlight` | 0.5 | 0.5 | 0.5 | 0.5 | 0.5 | 0.5 |
| `flareColor` | 0 | 0 | 0 | 1 | 1 | 1 |
| `flareVariant` | 3 | 3 | 3 | 0 | 0 | 0 |
| `flareGain` | 0.55 | 0.55 | 0.55 | 0 | 0 | 0 |
| `flareLength` | 0.8 | 0.8 | 0.8 | 0.5 | 0.5 | 0.5 |
| `clipShape` | 0 | 0 | 0 | 0 | 0 | 0 |
| `fringe` | 0.3 | 0.3 | 0.3 | 0.5 | 0.4 | 0.1 |
| `fieldCurve` | 0.25 | 0.2 | 0.15 | 0.6 | 0.85 | 0 |
| `flareThreshold` | 1.5 | 1.5 | 1.5 | 1.5 | 1.5 | 1.5 |
| `flareThickness` | 0.2 | 0.2 | 0.2 | 0.2 | 0.2 | 0.2 |
| `distortH` | 0.23 | 0.087 | 0.03 | 0.01 | -0.0104 | 0 |
| `distortV` | 0.19 | 0.064 | 0.01 | 0.01 | -0.0104 | 0 |
| `bowV` | 1.1 | 0 | 0.2 | 1 | 1 | 1 |
| `stretchV` | 0 | 0 | 0 | 1 | 1 | 1 |
| `frontRadius` | 0.98 | 1.02 | 1.08 | 0 | 0 | 0 |
| `frontAspect` | 1.1 | 0.88 | 0.76 | 1 | 1 | 1 |
| `frontMoveX` | 0.86 | 0.8 | 0.51 | 0 | 0 | 0 |
| `frontMoveY` | 1.35 | 0.9 | 1.2 | 0 | 0 | 0 |
| `fullStop` | 2.1 | 2.1 | 2.1 | 1.3 | 2.3 | 8 |
| `flareLens` | 1 | 2 | 3 | 0 | 0 | 0 |
| `chroma` | 0.21 | 0.18 | 0.15 | 0.24 | 0.14 | 0.06 |
| `chromaAxis` | 0.65 | 0.65 | 0.65 | 0 | 0 | 0 |
| `edgeSoft` | 0.25 | 0.15 | 0.1 | 0.6 | 0.85 | 0.1 |
| `vignette` | 0.38 | 0.36 | 0.23 | 0.5 | 1.2 | 0.15 |
| `vignetteOpen` | 2.1 | 2.1 | 2.1 | 2.2 | 2.3 | 8 |
| `vignetteStops` | 4 | 4 | 4 | 1 | 1.15 | 1 |
| `vignetteRest` | 0.5 | 0.45 | 0.35 | 0.1 | 0.12 | 0.7 |
| `veil` | 0 | 0 | 0 | 0.045 | 0 | 0.01 |
| `warmth` | 0.08 | 0.08 | 0.08 | 0.4 | 0.05 | 0 |
| `discRim` | 0.9 | 0.9 | 0.9 | 0 | 0 | 0 |
| `discRings` | 0 | 0 | 0 | 0.16 | 0 | 0 |
| `discLean` | 0.4 | 0.4 | 0.4 | 0.35 | 0 | 0 |
| `squeezeEdge` | 0.3 | 0.25 | 0.2 | 0 | 0 | 0 |
| `glow` | 0.5 | 0.45 | 0.4 | 1 | 0.7 | 0.4 |
| `astigmatism` | 0 | 0 | 0 | 0 | 0.24 | 0 |
| `softness` | 0 | 0 | 0 | 0 | 0.85 | 0 |
| `imageCircle` | 0 | 0 | 0 | 0 | 0.7 | 0 |
| `nearest` | 0.2 | 0.2 | 0.2 | 0.2 | 0.2 | 0.01 |
| `blurScale` | 1 | 1 | 1 | 1 | 1 | 0.1 |

## Aperture: `focus.stop`

`Lens.build(preset, modifiers, blurMetres, focus, aspect)`, field `focus.stop`:

- **Value:** the T number as the menu shows it, for example `2.1`. No unit, neither an index nor f/.
- **Range:** 1.3 to 16. Values outside are clamped.
- **When missing** (`nil`): the full aperture of the lens (DZOFilm Arcana 32mm T2.1, DZOFilm Arcana 45mm T2.1, DZOFilm Arcana 75mm T2.1, Helios 44-2 58mm T1.3, Petzval 85mm T2.3, DZOFilm X-Tract 18-28mm T8 Probe T8). A number instead of the `focus` table does the same.
- **Precision:** 256 steps, one is 1.0 %. The list of the menu arrives as 1.3 as 1.30, 1.5 as 1.51, 1.8 as 1.80, 2.1 as 2.11, 2.4 as 2.39, 2.8 as 2.80, 3.4 as 3.41, 4 as 3.99, 4.8 as 4.81, 5.6 as 5.58, 8 as 8.03, 11 as 11.01, 16 as 16.00.
- **What it does:** with the three Arcanas it reduces the cut of the discs and shortens the dashes and the veil of the flare. An aperture wider than the full one counts as full. Other lenses keep their shape.
- **What it does not:** the size of the blur. That is `blurMetres`, so `Lens.blurStrength(fov, T, boost)`. Send the same T to both.

## Order of the lenses

0 off, 1 `arcana32`, 2 `arcana45`, 3 `arcana75`, 4 `helios44`, 5 `petzval85`, 6 `xtract24`.
