# What the mod does and why

State of version 1.8.1. This is behaviour that has to stay, with the reason behind it. The exact guide for players is in `mod/package/`.

When behaviour changes, update both guides (`CinemaLenses-NAVOD.txt`, `CinemaLenses-README.txt`), both changelogs (`CinemaLenses-ZMENY.txt`, `CinemaLenses-CHANGELOG.txt`), the page text in `docs/nexus/` and the root `README.md`. Mark anything unreleased there with the version it comes in. Every release also changes the version and the zip name in `README.md`.

Where a statement comes from:
- `[game]` seen or measured in the test game (Linux, AMD, mostly 3440x1440),
- `[test]` proven only in the simulated game or in offline rendering,
- `[code]` only read in code.

**Scene**: a dialogue or a cutscene the game renders live. **Frozen picture**: the state after F3. **Play**: everything else outside photo mode.

## Keys

| Key | Photo mode (F1) | Running scene | Frozen scene (F3) | Picture frozen during play | Play |
|---|---|---|---|---|---|
| F2 | nothing | blur of the game, completely off, round again | same, visible at once | nothing | choice for the next scene, "completely off" applies at once |
| F4 | nothing | ultra subtle, subtle, full, round again | same, visible at once | compares pictures | choice for the next scene |
| F3 | nothing | freezes | goes on | goes on | freezes |
| F1 | key of the game | game refuses photo mode | menu of the mod | menu of the mod | opens photo mode |
| M | menu of the mod | nothing | nothing | nothing | key of the game |

In the menu: Q and E change the tab, R resets the open tab, T resets everything, X hides the menu, O leaves only the window in the picture.

## Gamepad

Tested with a virtual Xbox pad `[game]`, PlayStation only `[test]`. Nobody has held a real one yet. Keyboard and mouse did not change because of it.

| Button (Xbox / PlayStation) | Photo mode, menu | Running scene | Frozen scene, no menu | Frozen scene, menu |
|---|---|---|---|---|
| View / touchpad | with Menu opens photo mode (game) | game | nothing | nothing |
| Menu / Options | closes the menu | game | opens the menu | closes the menu |
| D-pad | rows and values | game | up and down focuses | rows and values |
| LB, RB / L1, R1 | tabs | F2, F4 | F2, F4 | tabs |
| Y / triangle | press R, hold T | game | nothing | press R, hold T |
| X / square | hide | freezes | opens the menu | closes the menu |
| A / cross | takes a photo (game) | game | nothing | nothing |
| B / circle | closes the menu, then photo mode | game | goes on | closes the menu |
| sticks, LT and RT | game | game | fly, turn, up and down | same |
| left stick click | nothing | game | faster flight until you let the stick go | same |

- The layout copies photo mode of the game. The mod only adds buttons the game does not use in that state.
- **During play the mod takes no button,** none is free there. Freezing during play stays on F3 only.
- X freezes and B goes on only when the button is **released**, so the game always gets both press and release, or neither, and no line of a dialogue is skipped.
- The scene buttons are in maps with the same priority as the dialogue and the cutscene, so a shop, the game menu and the fader over a dialogue get X, LB and RB themselves. The cutscene map is above shops and minigames, which do not open during a cutscene.
- **View does not freeze on purpose.** In dialogues with a skill check the game opens its help with it, elsewhere it closes hints.
- The hints in the menu follow `wh_ui_InputDevice`, as in the game. Through Steam Input a PlayStation pad may report itself as Xbox.
- Windows are not dragged with the pad, they have rows in "Place and size". Editing without the menu (O) is for mouse and keyboard only.
- After the keyboard, the first A or Menu in an open photo mode only switches to the pad. The game ignores a button that was pressed under a map of the mod.
- Unknown: a story cutscene, and whether the mod takes the dice game, where X scores, for a scene.

## Photo mode (F1)

### First opening
- Arcana 45, 21 mm, T2.1, focus on the face, camera speed 100, flares, halation, grid and light off: a photo starts clean and wide, with the lens already on. `[game]`
- These values are `PHOTO` in `tools/buildgame.py` and `M.photoUsual`. Never move them into `DEFAULTS`: the look of scenes and the meaning of 100 on the sliders come from there. `test/photo.lua` guards it.
- The game resets the grid at every opening. A player who turned it on keeps it until T or the end of the game (`M.grid`). `[game]`

### What is remembered
- Lens, flares, windows and colour profile stay for the next photo, even after loading a save, until the game closes. Nothing is written to disk. `[code]`
- Photos and scenes have separate settings, windows included, so that an extreme photo does not spoil dialogues.
- Another lens always sets its own focal length, otherwise 45 mm looks like 32. So 21 mm does not come back by itself after trying another lens. Intended.

### R, T and the menu
- Rows of the game (exposure, saturation, grain, character lights) go back to the value before the first change. The game itself remembers saturation, grain and light colours for the next photo, so "value at opening" could already be a changed one. `test/keep.lua` guards it.
- R and T do not turn on flares and do not set the focal length of the lens (`M.hasReset`).
- Seven tabs: Lens, Character, Flares, Windows, Picture, Light, Format. Everything is in the menu once: aberration, vignette, depth of field and field of view of the game have no rows of their own.
- The menu has a light transparent background and small type so that the picture stays visible.
- Moving a flare row turns flares on, moving a row of a window turns that window on. Otherwise the row looks broken.
- Fast clicks must not get lost. The game reports the second press of a double click as a release, the panel movie repairs it. `[game]`

### The saved photo
- The game takes the photo with E. While the menu is open E changes tabs, so close it with M or hide it with X first.
- No menu, window lines or focus bracket in the photo. Checked on real saved files with probe, window and profile at once. `[game]` X followed at once by E used to catch the menu, `test/random.lua` guards it.

### No lens
- "No lens" is the original picture until the player touches a row. Blur intensity over 100 adds blur of the game. Windows, profile, light and format work without a lens too.

## Play

- **During play the mod draws no lens, blur, vignette or flares in any state.** Versions 1.2 to 1.7 did, the code is gone on purpose. `[game]`
- The only exception is "completely off", which also hides the blur the game makes during play. The game menu, lockpicking and pickpocketing keep theirs. Menu, map and inventory `[game]`, the other two `[test]`.
- After photo mode, F3 and a scene everything goes back: depth of field, angle, near plane, camera speed and mouse sensitivity, rows of the game, weather, light, sound, time. See `M.Leave`, `M.StopStill`, `M.DriveRig()` without a parameter, and `M.LetGo` after a script error. `[game]`
- `r_DepthOfField` is the player's setting with one owner, `holdBlur`. Never set it elsewhere, or the player loses blur for good. The game profile does not store it. `[game]`
- Nothing goes into saves, helper entities have `ENTITY_FLAG_NO_SAVE`. `[code]`

## Running dialogues and cutscenes

### Starting state
- Every start of the game begins in state 2 and the blur comes on by itself with the scene. One state for all scenes (`M.strength.scene`), kept until the game closes.

| State | Name | What you see |
|---|---|---|
| 0 | completely off | everything sharp, blur of the game gone too |
| 1 | as in the game | original blur, no lens |
| 2 | Arcana ultra subtle | share 0.12 of the full blur, dark corners 0.4 |
| 3 | Arcana subtle | share 0.4, dark corners 0.4 |
| 4 | Arcana full | share 1, dark corners 0.7 |

- 0.12 is not a typo. Visible blur does not grow evenly: 0.2 looked like 64 to 73 % of subtle, 0.12 gives 67, 45 and 43 % in three shots, and the goal is half. `[game]`
- Full should blur about as much as the game, only with the character of the glass. Our lens **replaces** the blur of the game, they do not add up. `[game]`

### F2 and F4
- F2: the first press always gives the blur of the game, the next turns it off. F4 strengthens our lens; from off or from the blur of the game it goes to ultra subtle.
- After the start ultra subtle already applies, so the first F4 goes to subtle. Not a bug, the guide says it.
- Both work during play, to prepare the next scene.

### Wide shots are completely sharp
- When more than about three quarters of the body is visible, every blur goes away, that of the game too. Dark corners and lens character stay.
- The bones of the main character decide, not the camera angle: wide and tight shots often both have 22 degrees. Off from 0.72 of the body, back under 0.64. The gap stops flicker.
- After a cut the new state applies in the first frame, inside a shot it fades over 0.4 s. `[game]`
- A view without people is judged by distance: landscape is sharp, a close object keeps its blur.
- A main character whose face is briefly covered stays the main one for another second, so a pillar does not switch the blur off.
- The message after F2 and F4 in a wide shot says that it stays sharp. Otherwise the key looks dead.
- Code: `M.KeptBlur`, `findSubject`, `shownPart`. A real dialogue with a pulled-back camera was sharp in every state `[game]`; a hand-made wide shot from a story quest was never met.

### A face must be sharp
- In hand-made shots the game often focuses on a round number beside the face and hides it with a wide range of sharpness. A lens has no such range, so the face went soft. About a quarter of hand-made cameras were affected in the strongest state.
- `M.ShotFocus`: a face the game shows sharp gets focus on the eyes. A face the game blurs on purpose stays blurred.
- Focus moves only when the distance changes by more than 2 %, so it does not follow breathing.
- Checked on imitated cameras and in 31 real dialogue shots `[game]`. The scene from the original report was not replayed.

### What does not work in a running scene
- Barrel, aberration, flares, halation, windows, profile and split tone draw only in a frozen picture. A frozen scene therefore starts with them off, so that F3 changes nothing.
- Pre-rendered videos (78 files) cannot be changed.

## Frozen scene (F3)

### Purpose
- The game hard-codes photo mode off in dialogues and cutscenes. F3 replaces it: it stops time, sound and the spoken line and gives a free camera and the same menu.
- **F3 must not change the picture:** same blur, corners and angle, and no flash after the second F3.
- Changes in the menu of a frozen scene also apply to the running scene and the next ones. Focus, trim and focal length belong to that one shot (`M.OpenSceneLook`).
- F3 during play shares the look with photo mode, only the angle stays that of the player. Focal length therefore shows "Default", not 21 mm.

### F4 in a picture frozen during play
- Compares our lens, the blur of the game focused on the same place, and no blur. **Only the blur changes**, everything else stays, or the picture flashes.
- With flares or halation on, the first F4 only turns those off, because the blur of the game cannot draw them. The fourth brings them back.
- F2 does nothing here.

### Menu changes in the off states
- Rows that make blur (`M.blurRows`: lens, aperture, focus, trim, intensity, bokeh) turn on ultra subtle in states 0 and 1, so that the change shows.
- Windows, profile, light, weather, barrel, vignette and flares never do. Who chose "completely off" and lights a face with a window must not get blur back.
- The wheel does not focus in states 0 and 1, it would silently change the focus for later.

### Camera and close objects
- WASD, space and C, Shift, mouse. At most 5 m away.
- Close objects must not be cut open and the camera must not fly into them: it stops or slides. An eye up close is whole and sharp. `[game]`
- People are measured with spheres and cylinders around their bones, not with rays. Rays pass through people in dialogues and hit a wide column around them during play.
- **In a dialogue the close distance works only with the focal length of the shot.** With another focal length or zoom the camera stops about 30 cm from objects and backs off if it is closer. The angle belongs to the dialogue camera there.
- A slowed camera slows further in the last 20 cm before the centre of the picture, and stops instead of sliding on a frontal hit. Otherwise it slips off an eye or a coin.
- Crops and grass stay when the frozen camera turns (`M.KeepPlants`). It costs about 5 to 9 frames per second. `[game]`

### The second F3
- Returns time, sound, camera, rows of the game, weather and game texts. The look of the lens stays for scenes. What the game refuses is tried again (`M.GiveBack`, `M.SettleOwed`), so that time does not stay stopped.
- Keys of the frozen picture have priority `platform_interrupt` in `KEYS`, above the fader. With a lower one F3 at the end of a paid lesson hung the game for good. `[game]` `test/repairs.lua` guards it.
- F3 does nothing while a fade is running. Intended.

## Camera speed and the light

- Camera speed goes down to 2 %, for movement and mouse, with every lens.
- Photo mode reads the speed only when a key is pressed. So there is no soft start, a change applies from the next press, and movement has a floor of about 3 cm per second. For the slowest moves use F3. `[game]`
- The menu pointer never slows, only the camera.
- The light sits at the end of the lens, starts at zero, casts no shadows and is not stored.

## Macro probe (DZO X-Tract 18-28)

- Choosing it sets 24 mm, T8, centre focus and camera speed 20 (about 4 %). Another lens restores aperture, focus and speed unless the player moved them, but not the focal length.
- Only the probe offers 2 to 10 cm, the other lenses skip those values.
- In a frozen scene only the aperture controls its blur, not F4, and the message says so. In a running scene almost everything is sharp with it.
- In a frozen picture blur comes back within 0.6 m of an object even if the shot behind it is wide.
- Photo mode keeps the camera farther from walls and people and that value is locked. Real macro belongs to F3.

## Windows (power windows)

- Four windows, each with its own switch, plus one for all. Shape and look are separate rows. The model is DaVinci Resolve.
- In the Windows tab the shape shows in the picture and is caught with the mouse: inside moves, edge and points resize, the thin line feathers, the circle rotates. **Moving the mouse without pressing changes nothing.**
- What would be caught lights up before the press. Clicking the same place again goes through all overlapping windows.
- Lines must not stay in a photo or in play. They go with the menu, in other tabs, after X, and for 0.8 s after a change of light or colour, so that colour is judged on a clean picture.
- If the menu disappears during a drag, the camera waits 0.6 s. Otherwise the same hand movement turns the shot.
- Looks with a face sit on the face only when chosen and do not follow it.
- Scenes and photos have different windows. `test/hands.lua` and `test/together.lua` guard it.

## Colour profiles and split tone

- Ten looks, strength 0 to 100, split tone -100 to 100. Our own formulas in `shaders/looks.py`, no borrowed LUTs or film names.
- The profile comes last, over flares and windows, as a colourist works. Skin is protected except in Day for night.
- Without a profile the picture is bit-identical. `[test]` Play and running scenes do not use it.

## Flares and halation

- Flares follow real lights in the scene. Lowering the exposure must not create them, so the script sends exposure, contrast and white balance to the shader.
- Cold flares should look organic, not futuristic. The look of torches, candles and the sun is approved, leave it alone. Star Trek and Sci-fi stay last in the list and are never a default.
- Halation is a warm red-orange edge **around everything bright in the whole photo**, not only around lamps.
- Helios, Petzval and the probe have no anamorphic flares or ovals. Flares show only after choosing a look, a colour or the flashlight.

## Weather

- A row in photo mode and in the frozen picture. "From the game", R in the Light tab, T, leaving photo mode and the second F3 restore the weather. `[game]` A running scene does not keep it, on purpose.
- The mod never touches the weather queue the game saves. `BlendTimeOfDay` destroys it.
- If the level has another weather list than the mod (another mod or game version), the row disappears, there would be nothing to go back to. `[test]`
- If the weather was changing, clouds are drawn anew after the return and may look different. No other way was found.

## Messages and texts

- Messages after F2 and F4 come from our own movie `CinemaLensesMessage`. The line of the game skipped fast presses and showed nothing in a frozen picture. `[game]`
- The message names the real lens, the row in the menu always says "Arcana". The guide explains it.
- Messages of the game and other mods are hidden after 4 seconds in photo mode and at once after F3. They count game time and would stay forever.
- Subtitles and answers are hidden while the menu of a frozen scene is open, they sit in the same place.
- Player texts are short and plain, in all 16 languages. Lens names, keys and numbers are the same everywhere.

## Installing and updating

- Two equal ways with the same result (`test/install.sh`). Guides and the Nexus page list them first and in this order:
  - A, simple: extract the zip into the game folder and run `CinemaLenses-INSTALL.bat`.
  - B, by hand: copy `Mods` and `Engine` and delete the shader cache. Runs nothing, edits no game file, and every step has its reason.
- The `.bat` files stay in the main zip, with English comments; the guide says that anybody can read them first. Do not talk players into it and do not explain how to turn off Windows protection. Whether Windows warns about a downloaded `.bat` was not checked, so the texts do not mention it.
- `Mods` alone is not enough, shaders must be in `Engine`. Two conditional steps cannot go: `mod_order.txt` selects mods, and RainLightingFix needs another number in the shader table.
- Compiled shaders in the saved games folder win over the mod. Delete them when installing, when updating from 1.8.0 or older, and after any change of RainLightingFix. INSTALL always does. The first start is then longer. Never touch `saves`.
- After 1.8.0 or older `Engine/cinema_lenses_shaders.pak` and `cinema_lenses_rain.pak` must go, or the old lenses win. The mod reports another version after the start.
- Missing or mismatched shaders are reported on screen (`M.ShaderProblem`).
- Tested in the game (Linux, AMD, photo mode) with 1.8.1: an install by hand with and without RainLightingFix looks like 1.8.0. With the original shaders left in the cache, the face is blurred too and the vignette does nothing.
- Tested outside the game, by hand and with INSTALL: clean, from 1.8.0, 1.7.0, 1.6.3 and 1.3.0, RainLightingFix from the start, added and removed, folders with spaces and brackets, read-only files, uninstall. After 1.3 one harmless empty line stays in `pak.cfg`.
- After a game update or a file check in Steam nothing has to be repeated, except with RainLightingFix: Steam restores `pak.cfg`, the line of that mod is gone, our `IPL_ShadersBin-part1.pak` stays and windows silently stop working. The player has to put the line back and delete the cache. That Steam leaves foreign files in `Engine` alone is not tested.

## Next to RainLightingFix

Both mods must work at once. Windows and profiles then need `Engine/IPL_ShadersBin-part1.pak`, which INSTALL or the player copies only next to that mod. How it works and which version it fits is in `docs/game.md`.

## Known limits

- One setting for photos and one for scenes, both lost when the game closes. No presets.
- HDR is not supported, see below.
- A cutscene that starts with a wide shot has the blur of the game in its first two frames. `[test]`
- Up close textures lack detail. The camera can pass through a hat brim, a wide skirt near the ground, feathers, weapons and baskets, which are not in the body shapes.
- Centre focus passes through a flame. A distance in centimetres helps.
- A frozen scene lacks the three character lights and the crop, scripts cannot reach them. The location logo is always landscape.
- The script cannot read saturation: low saturation kills the sun flare. Extreme sliders can make a false flare by day. `[test]`
- Rain over a stopped picture does not wet the ground. Lightning was never seen.
- F3 also works in a shop. The lens draws over it, the second F3 restores it. `[game]`

## Open points

By importance.

1. **Lost presses of M.** In photo mode 3 of about 75 presses did not close the menu, in a second round 0 of 125. Cause unknown. `onLetter` in `mod/panel.lua.in` drops an M within 0.6 s of the previous one, not proven to be the reason.
2. **Head twitch.** After the second F3 a person about 1.5 m away turned the head for one frame, in 3 of 4 tries with the probe during play, never in a dialogue. Unknown whether 1.7.0 did it.
3. **Square patches on the white of an eye** up close. The game draws them, they are there without blur and shadows, and from 5 cm about a third of the size. Not our bug, it only looks like one.
4. **HDR.** Never tried in the game. `LensFromDisplay` clips the picture to 0 to 1, a simulated sky went grey. The mod knows about HDR only for the contrast row (`M.IsHdr`), a fix would have to tell the shader.
5. **Long story cutscenes.** The test save cannot start one. Two short wide single-camera scenes were tried. Cuts, close-ups, skipping and loading during F3 were never seen.
6. **Presets that survive closing the game.**
7. **Quitting or a crash after F3.** The game stores `cl_fov` in the profile, so the mod changes it only for a few frames. Not tested.
8. **Torch.** A reported pulsing glow at night could be neither reproduced nor ruled out. The flame of a sharp torch by day may stay soft.
9. **Fine leaves in a photo** can flicker with blur, and Helios at T1.3 draws white dots on twigs against the sky. Known since 1.7.0.
10. **Petzval 85** is close to the real glass, not equal. The rim of its discs is softer and thicker.
11. **R pressed together with an arrow** in the Weather row can end on "Clear". A second R helps.
12. **Blurred first frame after F3** when the camera had flown away, probably motion blur of the game. 1.8.1 and 1.8.2 do it alike, even without flying.
13. **Weather in a running cutscene.** Only the frozen one has it. A separate choice is undecided.

## Rejected, do not bring back

- **Lenses** Blazar Remus 45 and 65, Atlas Mercury 42, ARRI Signature and Meyer Trioplan 100. Replaced by Petzval 85 in 1.4.0.
- **"Focal length from the camera"** in photo mode with a lens. It gave wrong focal lengths. "Default" after F3 is something else: the angle of the frozen shot.
- **Lens, blur, vignette and flares during play**, a tab for play, and a row that takes over the look of a photo.
- **Comparing with F4 in scenes.** Only in a picture frozen during play.
- **Second rows of the game** for aberration, vignette, depth of field and field of view.
- **One long list of settings,** a dark background over half the picture, large type.
- **A window that follows the mouse without a press.**
- **Swirl the other way.** Right means more swirl. Barrel bulges outwards, a pincushion picture was rejected.
- **Direction of the three lights in a frozen scene.** The rows did nothing.
- **Halation, flares and grid on from the start of a photo.**
- **24 mm in the Focal length row.** It would shift the numbers of all longer ones. The guide recommends 25 mm.
- **F6** for switching the lens. F2 since 1.2.2.

## Symptoms players report

Ask for the mod version first, several reports came from an older one. Then how it was installed: what `INSTALL.bat` said, or whether both `Mods` and `Engine` were copied, and after 1.8.0 whether the old files were deleted. In a clip look for the open tab, the numbers in the rows, the lens, the state, and whether it is photo mode, a running scene or F3. Keep what is visible apart from guesses about the cause.

| Report | Usual meaning |
|---|---|
| a row "does nothing" | state is off, wrong lens, or our shader did not load |
| the barrel only zooms | our shader is not running: a conflict with another mod or an old cache |
| flicker | small sharp points jump between frames in a still picture |
| a flash | one wrong frame when switching |
| falls apart into particles | the camera flew into an object, or the near plane cut it |
| focus is broken | soft face in a close shot |
| more extreme | a longer slider, the default stays |
| crazy aberration | colour edges too strong or coarse, mostly by day |
| "cutscene", "free mode", "photo mode" | often mixed up, check in the clip which state it is |
