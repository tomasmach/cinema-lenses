# How the game behaves

Behaviour of Kingdom Come: Deliverance II 1.5.6 (CryEngine, DX12) that a script change can trip over. Scripts: `mod/lenses.lua.in` (main, table `M`), `mod/panel.lua.in` (menu, `P`), `mod/hands.lua.in` (windows by mouse, `H`), `mod/pad.lua.in` (gamepad, `M.pad`). `tools/buildgame.py` makes keys, menu rows and texts.

Where a statement comes from:

- **(game)** seen or measured in the running game.
- **(game code)** read in the disassembly of `WHGame.dll` or in game data, not checked in the running game.
- **(mod)** what the code of the mod assumes.

Terms: "photo mode" is that of the game (F1), "frozen scene" is the stop by the mod (F3, `M.still`), "shot" is a dialogue or cutscene (`M.shot`), "step" is one call of `M.Step`.

## What Lua can do

- Lua 5.1. No `io`, `os` has only `clock` and `time`, `loadlib` is empty. The script cannot write anywhere, so settings end with the game. (game code)
- The main chunk may have 200 local variables and only about a dozen are free, `tools/locals.py` counts them. Put new things into tables or a `do ... end` block.
- `loadfile` works even on paths outside the game, handy for development. It must not be in a release, `tools/release_game.py` checks.
- `System.GetPostProcessFxParam`, `System.GetCVar` and calls of Flash movies return a number or a text, hence `tonumber(...) or 0` everywhere.
- `clr_VisualArtifacts_ColorTint` can be written but not read. It takes a table `{ x, y, z }`. (mod)
- Photo mode rows of type `EngineParameter` (colours of the three lights, saturation, grain) cannot be read or written from Lua. Read them from the menu movie, write them through `writeByGame` in the panel. (game)
- There is no way to ask "is aiming a bow", "is a minigame running" or "is the inventory open". (game code)
- `System.LoadTextFile` also reads from paks. The mod checks the shader version and the weather list with it.

## A step in every frame

- `M:OnGameplayStarted` starts the chain `Script.SetTimer(0, run, {}, true)`. A zero timer fires once per frame. The fourth argument keeps it alive in a pause, photo mode needs it. (game)
- Loading a save drops all timers. Every start makes a new chain and raises `M.chain`, the old one ends itself by that number.
- Order in a frame: timers, the cutscene camera, entity scripts. So the cutscene camera overwrites what a timer wrote in the same frame. (game)
- The step after the cutscene camera comes from an invisible `Fog` entity (`M.KeepHook`), whose script calls only `SetFog` every frame; the mod replaces that method with `M.AfterFilm`. It lives only during a cutscene and shortly after.
- An error must not stop the chain. `M.Tick` catches it, releases the frozen scene, restores the game and logs it once with the prefix `[CinemaLenses]`.
- A game call can fail in the middle of restoring. `M.GiveBack` retries up to 60 steps, otherwise one error leaves time stopped.

## Which state the game is in

| State | How the mod knows | Watch out |
|---|---|---|
| Play | `M.shot` is nil | Draws nothing, only holds "completely off" through `r_DepthOfField`. |
| Dialogue | `player.human:IsInDialog()` and the camera away from the player's eyes | The game writes `Dof_User_*` every frame. |
| Engine cutscene | `M.WatchFilm`: a nudged `Dof_FocusMinZ` moves | Known only after two frames. |
| Other cutscene | `Dof_User_Active` and the camera far from the player's head | Lasts until the camera is back in the eyes. |
| Photo mode | `Dof_Active` and the mark `Dof_CenterWeight` = 7 | Key actions do not reach Lua. |
| Frozen scene | `M.still` | `t_Scale` is 0 but the game is not paused. |
| Game menu | `Dof_User_FocusDistance` 0 and `Dof_User_BlurAmount` 1 | The menu keeps whatever range it finds, do not compare it. |
| Lockpicking | `Dof_User_*` exactly 1, 0.1, 1 | Not tried in the game with blur off. |
| Pickpocketing | `player.human:IsPickpocketing()` | Not tried in the game with blur off. |
| Inventory, map | `System.GetCurrTime()` stands for 0.25 s | No blur of their own. |
| Loading | event `OnUnloadStart` | A real load during F3 was never tried. |

`M.Shot`, `M.HasMenuBlur` and `M.IsGameBusy` decide. Screens whose background the game blurs keep it even with "completely off".

### Photo mode

- The game refuses it in dialogues, cutscenes, shops, loading, skipping time and pickpocketing. The ban is a constant in the code and cannot be bypassed (game code), hence F3.
- Rows come from `Libs/Tables/Photomode/PhotomodeMenu.xml`, which the mod replaces as a whole. A row with `UseDefault="true"` is set at every opening, and closing restores the original. Hidden items (`PhotomodeSettingHidden...`) set a value without a row; the mark of the mod works that way.
- Row ids `Control_N` keep counting over all openings. `M.FirstMenuRow` finds the first: `GetValue` returns -1 only for a row that does not exist.
- An open menu does not read values again. Tell it about changes with `M.TellMenu`.
- The grid is reset at every opening, `M.grid` holds the choice. Changed saturation, grain and light colours are remembered until the next visit, `P.FindOwn` holds the defaults. (game)
- The camera stays within 5 m of the player character and about 15 cm from walls and bodies. Scripts cannot change it. (game)
- `wh_photomode_CameraBaseSpeed` is read only when a key is pressed. A version with a soft start ran at a quarter of the promised speed. (game)
- The slowest movement is about 2.6 cm/s. Below it position rounding turned the camera up to 39 degrees aside, `slowest` computes the floor. (game)
- A movement key held while photo mode loses its key map keeps the camera going. `M.StartEdit` waits until it stands. (mod)

### Dialogues

- Standard dialogue cameras are computed, focus follows the face within 9 cm. Cameras placed by hand in quests often focus on a round number beside the face, or on 0, behind a wide range. (game and data)
- 4452 of 10942 cameras in the data have blur off, so `Dof_User_Active` 0 does not mean "no dialogue".
- The game draws copies of people named `DialogTwin_NAME`. The originals stand invisible elsewhere in another pose. Copies reach their places only in the first frames after a cut, the mod gives them 0.15 s. (game)
- Camera, angle and focus change in the same step at a cut. (game)
- After a dialogue `Dof_User_*` stay at 0.5, 1, 1. Those are not values of a shot.
- `IsInDialog()` stays true during the fade at the end of a lesson, too late to tell the end. (game)

### Cutscenes

- Engine cutscenes write `Dof_Active`, `Dof_FocusDistance`, `Dof_FocusRange` and `Dof_BlurAmount` every frame and leave `Dof_Active` at 0. `M.EndFilm` cleans up.
- The mod recognises them by adding a thousandth to `Dof_FocusMinZ` and watching it move twice in a row. So a wide cutscene has two frames of game blur at the start, a known limit in `test/flow.lua`.
- Pre-rendered videos cannot be changed.
- Only sequences started by script were tried, mostly `setkaniVRatbori_retinueLeave`. Never a real story cutscene with cuts.

### Combat and player states

- Combat has no branch, because nothing draws during play. `player.soul:IsInCombatMode()` and `player.player:IsLockedToOpponent(id)` exist (game code), there is no combat event.
- Injury and slow motion use `FilterRadialBlurring_*`, drunkenness and poison `FilterChromaShift`, berserk `FilterArtifacts_Grain`. The mod borrows them only in photo mode and the frozen scene. (game code)

### Menu, shop and loading

- The game menu stores eight blur values when it opens and restores them when it closes, including those of the mod. `M.CleanUp` removes leftovers. (game code, restoring seen in the game)
- F3 works in a shop and draws the lens over the goods. Esc does not help there, only the second F3. (game)
- After `OnUnloadStart` one more step of the old chain may come and write values back. So raise `M.chain` first, clean up after. (found outside the game)
- After loading `player` can be a new table, `M.BindKey` hooks `OnAction` again.

## Keys, maps and faders

### Priorities

They are in the game's `Libs/Config/defaultProfile.xml`. An active map with `exclusivity="1"` mutes every map below it.

| Priority | Number | Who has it |
|---|---|---|
| `default` | 1 | walking and fighting |
| `gameplay` | 3 | riding, sitting (exclusive) |
| `minigames` | 5 | `dialog`, lockpicking, pickpocketing (exclusive), opening photo mode |
| `apse_base`, `apse` | 7, 8 | inventory, shop |
| `cutscenes` | 10 | `cutscene`, `text_cutscene` (exclusive) |
| `menu` | 11 | game menu, end of the game (exclusive) |
| `overlays` | 12 | loading, `photomode_base`, `photomode_camera`, `photomode_menu` (exclusive) |
| `cheats` | 13 | mod: `cinema_lenses_f2`, `cinema_lenses_f3` (not exclusive) |
| `minigames`, `cutscenes` | 5, 10 | mod: `cinema_lenses_pad_talk`, `cinema_lenses_pad_film` (not exclusive, only in a running scene) |
| `fader` | 15 | `fader`, `fader_fading`, `no_input` (exclusive) |
| `platform_interrupt` | 16 | mod: `cinema_lenses_still_move` (exclusive, only after F3 and with an open panel or editor) |

### The fader hang

- F3 just as the game starts to fade (end of a paid lesson, skipping time): the picture stands, no key works and the game has to be killed.
- The fader map with priority 15 takes all keys below it and cannot end, because the mod holds time at zero. The maps of the mod used to have 12 and 13. (game)
- So the map of a frozen scene must be above `fader` and must itself contain F2, F3 and F4. `test/repairs.lua` guards it with the map model in `test/keymaps.lua`.
- During a running fade the mod hears no keys, so a fade cannot be frozen. The fix was seen on a lesson, not on a cutscene that ends with a fade.

### How a key reaches the script

- `ActionMapManager.LoadFromXML` only adds maps and refuses an existing name. Map changes need a restart of the game.
- An action without a C++ handler arrives as `player.OnAction(self, action, activation, value)`. The mod wraps it and passes foreign actions on. `activation` is "press", "release" or "hold"; the mouse sends axes `maxis_x` and `maxis_y`.
- While the game is paused (`CryAction.PauseGame`) Lua gets no keys. So F3 stops only time. `PauseGame(false)` would also cancel pauses that belong to menus. (game code)
- In photo mode nothing reaches `OnAction`, even with our map on. (game) Turning on `cinema_lenses_still_move` there only keeps keys from the game. The invisible movie `CinemaLensesKeys` with `keyevents="1"` reads them: special keys give a code with press and release, letters and digits only the typed character, repeated while held.
- Characters depend on the keyboard layout, so `DIGITS` also knows the Czech digits. Q, E, R, T, X, M and O need Latin letters.
- Photo mode acts on release: E takes a photo, X hides the help, M toggles the menu, Esc closes. Whoever uses a key on press must hide it from the game until release (`M.EndEdit`, `pass` and `stepAside` in the panel).
- Do not turn on `photomode_*` maps after photo mode. They are exclusive and the player would lose control.

### Gamepad

Tried in the game with a virtual Xbox pad.

- Maps carry the attributes `xboxpad` (`xi_a`, `xi_back`, `xi_triggerl_btn`, sticks `xi_thumblx`) and `pspad` (`pad_cross`, `pad_touch`, `pad_l2`, `pad_sticklx`), both valid at once. `tools/pad.py` holds the list.
- View and Menu together open photo mode (`photomode_enable`). Inside the game uses A photo, X help, Menu settings, B exit, Y default, LT and RT up and down, both sticks and the D-pad.
- In a dialogue the game uses Menu, A, B, Y (crimes), D-pad and sticks, in a cutscene only Menu and B. LB, RB, X and stick clicks are free. View is not: `help_dialog` and `close_tutorial` use it and are not exclusive, so the mod would get it too.
- During play no button is free. (game data)
- `wh_ui_InputDevice` tells what the player holds: 1 keyboard and mouse, 2 Xbox, 4 or 16 PlayStation (game code). Every input changes it, in photo mode too. The script only reads it.
- In photo mode `OnAction` is silent because of the pause. The graph `CinemaLensesPad` reads buttons instead: the node `Input:ActionMaps:ActionListener` reports press and release of buttons of an action `map:action`, even with the map off and the game stopped, and calls `Pad` of the movie `CinemaLensesKeys`. It listens only after `UIAction.StartAction`, which `P.Forget` does. (game)
- The node `Input:Key` reports nothing in the released game, not even with `NonDevMode`. (game)
- **After maps change the game sends the press again,** even right after the release, to the script and to the maps just turned on. The button that ended a pause then started its own action in the game. So `M.pad` begins and ends a pause 0.03 s after the release, and `Pad.IsEcho` drops the repeat. (game)
- **The game accepts a button only in a map that was already on at the press.** Handing a key over between press and release, as with the keyboard, fails for A and Menu. With a pad `photomode_base` stays on under the open menu and the panel only hides before a photo. (game)
- Movies cannot tell a pad: they get a key event for it with code 0. (game code) `cry_onController` is called only for the game's own screens.
- **The left stick moves the mouse pointer** (`r_MouseControllerEmulation` 1) while it is on. So with a pad the panel drops mouse events except releases.
- Button icons are in `Libs/UI/Textures/buttons`.

## Flash movies and UIAction graphs

- Our movies: `CinemaLensesHands` (layer 57), `CinemaLensesPanel` (58), `CinemaLensesMessage` (59), `CinemaLensesKeys` and `CinemaLensesWindows` (60). They draw with time stopped. (game)
- Movies, `Libs/UI/UIElements`, graphs and key maps load when the game starts. Changing them needs a restart, not just a script reload.
- Do not change a movie inside an event it is reporting. Events wait in a queue (`P.queue`, `H.events`) for the next step.
- Every opening checks `IsReady`. If the panel does not answer, the page of the game comes, then plain text (`M.menuNames`).
- `UIAction.SetVisible("Menu", 0, "_root", false)` also hides the pause menu, both use one movie. `P.Close` must bring it back.
- `UIAction.IsVisible(element, instance, clip)` tells whether a clip is visible, not whether the element is open.
- `gfx_draw` 0 hides the whole interface with our menu, `hud_hide` does nothing. (game)
- `System.DrawText` has no Czech letters, so the fallback text menu is in English.
- **Lost second click:** the game reports the second press of a double click as a release. (game) A release without a press within 0.6 s of the last release counts as a press, in `tools/panel.as` and in `H.Take`. Every new movie with buttons needs it.
- A graph in `Libs/UI/UIActions` starts with `UIAction.StartAction(name, { arguments })`. The result comes some frames later or never, so every wait has a limit and a fallback.
- `CinemaLensesView` gives the picture to a view tied to an entity, `CinemaLensesPlayerView` to the player's view (`tools/view.py`), `CinemaLensesWeather` loads a weather list (`tools/weather.py`).
- The angle must reach the node `Camera:View` together with `Enable`, alone it would aim at a view that may not exist.

## Borrowed variables and parameters

A shader has no inputs of its own. Values travel in variables and parameters the game does not use, or uses elsewhere.

| Group | In code | Whose it is in the game |
|---|---|---|
| Menu rows as variables | `CV`, `WINDOW`, `GRADE` in `tools/buildgame.py` | remains of multiplayer and engine debugging, no reader found |
| Menu rows as effects | `FX` there | `Dof_User_*` and `Dof_BlendSpeed` of dialogues, `FilterRadialBlurring_*` of injury |
| Blur code | `Dof_BlurAmount`, `Dof_FocusMin`, `Dof_FocusMax`, `Dof_FocusLimit` with `Dof_FocusRange` -1 | cutscenes and menus |
| Glass and flare code | `r_dofMinZ`, `r_dofMinZScale`, `r_dofMinZBlendMult` | near blur of the game |
| Windows | `WINDOW_CODES` in `mod/lenses.lua.in` | picture noise, grain, colour shift |
| Profile and split tone | `clr_VisualArtifacts_ColorTint` | nobody |
| Switch of the full-screen pass | `VisualArtifacts_Interlacing` 0.02 | interlacing |

- During play and in a running shot never write carriers from `FX`, you would overwrite a dialogue or an injury. Settings come from `M.scene` there.
- Choose a new variable without the cheat flag and without saving to disk, check in the game that it keeps fractions, and add it to `CV`. Variables stored in the game profile are not free.
- Everything goes through 32-bit floats, so whole codes must be under 2^24. `M.SendPhotoGlass` reads the number back and sends a plain code if it differs.
- The game smooths some parameters over time. A half-way code is another valid code, and with time stopped nothing moves. Use `M.SetExact`: one write moves the target, a second with `r_PostProcessParamsBlending` 0 the value itself. Restoring must be exact too, the pass switch once stayed at 1e-44 instead of zero. (game)
- `Dof_FocusMinZ` shares a constant with the glass code. At rest it is 0.4; over 0.45 it would change the code, so the mod then holds it at zero.
- Write `Dof_FocusMinZ` at most once per step. Undecided what the game takes: a comment in our code says the mean of the frame, the disassembly says the last write.
- The game uses the full-screen pass for its own effects, and they are missing when our shader draws it. One more reason why windows and profiles do not run during play.

### Layers of the game's blur

1. `Dof_Active` 1 is the top layer (cutscene, photo mode, mod). `Dof_FocusRange` under zero switches to `Dof_FocusMin`, `Dof_FocusMax` and `Dof_FocusLimit`.
2. `Dof_User_Active` 1 is the layer of dialogues, menus and minigames.
3. `Dof_Tod_*` is haze of the time of day, only with `r_DepthOfField` 2.

- The top layer hides the lower ones, blur does not add up. (game)
- Under the top layer the dialogue layer sinks to zero and returns at `Dof_BlendSpeed`. Without the value 1000 the background is sharp for a quarter of a second after a cut, `M.ShowUserBlurAtOnce` writes it. (game, scripted camera)
- A layer that is off keeps old values. Ask for its `Active` first.
- Blur of the game grows with the square of the distance from the focus plane and is full half a range behind it.
- `r_DepthOfField` is the player's choice (default 2) with one owner, `holdBlur`. The profile does not store it. (game)

## Camera, angle, near and far plane

- `System.SetViewCameraFov` takes radians and fixes the near plane at 0.25 m and the far one at 1024 m; the game sees 8000 m and the landscape turned grey. (game) Only a last resort in `M.SetCameraFov`.
- The frozen camera opens with its own view on the entity `CinemaLensesView`. It sees as far as the game, but its near plane is 25 cm and a new angle comes some frames later.
- `CryAction.SetViewCameraByAngles` keeps near plane and angle of the previous frame. Without an own view the camera is placed with it.
- Only the player's view can do half a centimetre: it takes the near plane from `wh_pl_NearZ` and the angle from `cl_fov` even with time stopped. So the mod lets the player draw one frame and flies on with that near plane (`M.TakeCamera`, at most a second).
- That frame must not be seen. `ImageGhosting_Amount` 1 shows the previous one instead, but only if it ran before, hence two steps at 0.1. (game: none of 28 frames showed the wrong place) While `M.still.take` is set, measure nothing from the camera position.
- In a dialogue the angle belongs to the dialogue camera. With another focal length or zoom the near plane stays at 25 cm and the camera backs off (`M.StepBack`).
- The game stores the angle in the profile, and `cl_fov` and `cl_hfov` convert into each other. The mod changes them for a few frames and restores `cl_hfov`.
- `CryAction.ResetToNormalCamera` works in the next frame. Until then `M.isReturning` holds and nothing is measured.
- Positions come in steps of about a quarter of a millimetre, coarser far from the corner of the map. Count small moves from the starting point, not from map coordinates. `M.Steadied` evens out slow close flight by turning.
- `System.GetViewCameraFov()` returns vertical radians, `wh_photomode_CameraFoV` and `cl_fov` are degrees.

## People, bones, rays and shapes

- `System.GetEntitiesInSphere` walks the whole world and costs 3.5 to 4.6 ms, at most once per second. `System.GetPhysicalEntitiesInBoxByClass` with `NPC`, `NPC_Female` and `Player`, measuring 12 people included, takes 0.083 ms. (game)
- The bone `Head` is at the base of the skull, the face is about 9 cm in front. Eyes are `LeftEye` and `RightEye`, or `eye_left_bone` and `eye_right_bone`. Women have left and right swapped, men have the eye bones deeper.
- An unknown bone returns nil and logs a line, do not ask every frame. (game code)
- `Physics.RayWorldIntersection(from, direction, ...)` takes a direction with length, `System.RayWorldIntersection` an end point. The first can skip at most two entities and returns `entity`. (game code)
- In a dialogue rays pass through people, in the played world they hit a wide column long before the face. Hence our shapes of spheres and cylinders between bones (`HEAD_BALLS`, `BARS`, `M.Bodies`). They are the same for everyone and do not know wide hats, plumes, weapons or baskets. (game)
- The ray for a face starts 25 cm in front of the camera, because some game cameras stand inside a post. Rays pass through flames.
- The frozen player character has no head in the played world, and it shows from outside. (game)

## Time, sound and what goes on after F3

- `t_Scale` 0 stops the game (game) and the interface clock, so messages of the game do not show. `t_GameScale` would stop only game time. (game code)
- Real time is `os.clock()`, game time `System.GetCurrTime()`. Camera movement, key repeat and message timeouts after F3 must use `os.clock()`.
- The timer of the mod, our movies, keys and sound go on. `wh_snd_pauseall` stops sound and the separate command `wh_snd_unpauseall` starts it; `wh_snd_pauseall 0` does not.
- The cutscene camera also goes on, hence `Movie.PauseSequences()` and `Movie.ResumeSequences()`. It writes again only some frames after resuming, `M.bridgedUntil` covers the gap.
- Entity scripts get no steps after F3.
- Messages of the game and other mods count game time and would hang for the whole pause. In photo mode `HideInfoText` closes them, in a frozen scene only hiding the clip `InfoText` helps. So `M.Say` draws our own.
- Wheat and grass are prepared for a new view only while time runs. Without `e_MergedMeshesForceUpdate` 1 they vanish after a turn or zoom. (game)
- Hands and heads keep their last pose. Someone not animated yet stands with arms spread. (game)

## Weather

- Do not use `EnvironmentModule.BlendTimeOfDay`. It drops the weather queue, which is saved, and Lua cannot read the original. (game code)
- The mod loads the whole weather list again with every profile looking the same (`tools/weather.py`). The queue stays and the original list brings back exactly what it wanted.
- With time stopped the game does not take the new list by itself, so `mix` moves `e_TimeOfDay` for a moment. The first frame still shows the old mix.
- Rain does not change without time, `wh_env_RainIntensityOverride` forces it (-1 is off).
- Clouds are redrawn after the return and differ if the weather was just changing. (game)
- The row shows only if the map's list equals ours (`M.HasWeather`), so it silently disappears after a game update or next to another weather mod.
- `EnvironmentModule.ForceImmediateWeatherUpdate()` is empty in this version despite the documentation. (game code)

## Saves and the profile

- Helper entities and changed weather must not get into a save. Every new entity needs `SetFlags(ENTITY_FLAG_NO_SAVE, 0)`. `CinemaLensesView` has no flag, the mod only deletes it when the scene goes on.
- Nobody ever saved in the test game. That nothing gets in follows from the code and the restored values, not from a test.
- The profile stores the view angle and the player's options, but not `r_DepthOfField`, `i_mouse_sensitivity` or the row carriers.
- Never call `Calendar.SetWorldTime`, it moves the real world time and that goes only forward.

## Texts and languages

- Texts are in `Localization/<Language>_xml.pak`, file `text_ui_menus__cinema_lenses.xml`: key, English text, translation. All 16 languages of the game folder; Steam lists 15, without Vietnamese. (game data)
- Czech and English are `T` and `STATES` in `tools/buildgame.py`, the other 14 have files in `mod/texts` with the English source beside every translation. If English changes or a translation is missing, the mod shows English and `test/languages.py` fails.
- A word equal to English must be listed in `same`, or the test takes it for forgotten. `game` holds better names for rows the game translates badly.
- The game picks the font by language (`Libs/UI/fontconfig.xml`): Chinese, Japanese and Korean have their own without a bold cut, all others use `Kingdom Come Regular`. (game data, seen in the menu player)
- A label narrows to fit; a value, a tab part, a message and the help of the windows do not. `test/languages.py` checks widths with the real fonts.
- Keys are written with an at sign, `@ui_lens_...`, and are translated even inside a longer text.
- Texts for XML go through `escape`, "Teal & Orange" would break the file.
- Only Czech has a decimal comma (`P.hasComma` in the panel and the distances in `buildgame.py`).

## Loading the mod, paks and shaders

### Mods and Engine

- `Mods/cinema_lenses/Data/*.pak` is mounted under `data\`. The game runs `Scripts/Mods/cinema_lenses.lua` itself. The released game reads no loose files except `mod.manifest` and `mod.cfg`.
- Shaders are read only from `engine\`, so the pak is in `Engine/`, not in `Mods`. A pak opened later wins.
- For each line `X.pak` in `Data/pak.cfg` the game first tries `IPL_X.pak`, then `X.pak`, each also in parts `-part0`, `-part1` until one is missing. So `Engine/IPL_ShadersBin-part0.pak` opens without editing `pak.cfg`. A whole `IPL_ShadersBin.pak` must not be beside the parts. (game code `1804d45c4` and `1804d46fc`, game)
- A `pak.cfg` line without a file is skipped; with a leading exclamation mark it would be required.
- If `Mods/mod_order.txt` exists, only mods listed in it load.
- Only one mod can change the photo mode table, whole files are not merged.
- `IPL_ShadersBin` opens before `ShadersBin.pak` and the later one wins. It can override compiled shaders and `lookupdata.bin`, which are only in `ShaderCache.pak` with the lowest order. `.cfxb` files are also in `ShadersBin.pak`, so they still need a `pak.cfg` line, as RainLightingFix has. (game)
- The game looks for a compiled shader first in `Saved Games/kingdomcome2/shaders/cache`, then in paks. It stores variants there that paks lack, including original shaders, which would cover ours. So installing deletes it, and the first start takes longer. Only `r_ShadersAllowCompilation 0` skips it, and then the game would not compile what it lacks. (game code, game)
- Our pak has every variant of its five shaders, so updating the mod does not need the cache deleted.
- The shader pak and `lens_pack.lua` are a pair from one build. The script compares `cinema_lenses_version.txt` and reports a mismatch (`M.ShaderProblem`).
- Do not change files under a running game. It once hung afterwards, probably because of it.

### RainLightingFix and other shader mods

- For every shader the game compares the source number in `lookupdata.bin` with the loaded `.cfxb`. If they differ, it drops all compiled variants of that effect and compiles the source itself.
- RainLightingFix replaces `posteffectsgame.cfxb`. Without our fix the barrel only zoomed and aberration and vignette did nothing, while blur worked. So those are now drawn with the blur, and only windows and profiles need the fix below. Both mods work together (game; it did not rain during the test).
- `tools/rain.py` makes a small pak: a copy of our table with the number of that mod for `UberGamePostProcessPS`. It opens after the main one, hence `IPL_ShadersBin-part1.pak`. In the zip it is in `CinemaLenses-RainLightingFix`; without that mod it must not be in `Engine`.
- It must come from the shader pak of the same release, `tools/release_game.py` does that. An old one turns off four of the five shaders, so every lens (from the paks, not the game).
- It fits only version 1.0.2 of that mod (file of 15 December 2025; the page header on Nexus wrongly says 1.0.1). With another version windows and profiles vanish silently, lenses stay. (game code)
- After adding or removing that mod copy or delete the file and delete the cache.

### Game update

After a new game version check: whether it ships its own `Engine/IPL_ShadersBin*.pak` (names would collide and uninstalling would delete a game file), the files the shader pak is built from (`toolchain/`), the photo mode table, the weather list in all three maps, the priorities in `defaultProfile.xml`, the carriers, and `<version>1.5*</version>` in the manifest. The shader table in our pak is a full copy from 1.5.6 and would cover a new one.

## Calls that crash, hang or break the game

| Call | What it does |
|---|---|
| `human:ForceMount(...)` | Crashed the game. (game) |
| `ActionMapManager.IsFilterEnabled(...)` | The game hung and had to be killed. (game) |
| `human:InterruptDialogs()` | No crash recorded, it made a sitting person stand up. Interferes with a running dialogue, do not call. |
| `CryAction.PauseGame(true)` | The mod stops getting keys. `false` also cancels pauses of others. (game code) |
| `t_Scale` 0 without a map above `fader` | Hang at the end of a lesson, see above. (game) |
| `EnvironmentModule.BlendTimeOfDay(...)` | Destroys the saved weather queue. (game code) |
| `System.SetViewCameraFov(...)` | Cuts the landscape off at 1024 m. (game) |

- The game takes about 9 GB of memory. Twice the system killed it because the memory was full, not because of the mod.
- Crashes of `gamescope` on a second screen recording belong to the test setup.

Open questions and untested cases are in `docs/behaviour.md` and `docs/testing.md`.
