# Cinema Lenses

A mod for Kingdom Come: Deliverance II that gives photo mode, dialogues and cutscenes real film lenses. Players extract a zip into the game folder and run the installer, or copy two folders by hand. Latest release 1.8.1, game 1.5.6.

Before you change something, read its doc. Almost every sentence there cost a bug in the game.

| You change | Read |
|---|---|
| anything the player sees or presses, or you got feedback | `docs/behaviour.md` |
| scripts, keys, menu, camera, people, weather | `docs/game.md` |
| image, lenses, flares, colours, performance | `docs/image.md` |
| tests, the test game, a release | `docs/testing.md` |
| the shader format of the game | `toolchain/README.md` |

## Never give these up

1. **The game stays untouched.** During play the mod draws nothing. After photo mode, F3 or a dialogue every changed value comes back, even if the player leaves in the middle. Nothing goes into saves.
2. **F3 does not change the picture,** and nothing flashes after the second F3.
3. **Wide shots are sharp, and so is a face in a close-up.**
4. **The approved look does not move.** Prove it with `shaders/harness/run.sh compare.py photo`.
5. **Installing is simple,** works over every older version and next to the RainLightingFix mod.

## Layout

- `mod/`: scripts (`lenses.lua.in` main, `panel.lua.in` menu, `hands.lua.in` windows by mouse, `pad.lua.in` gamepad), `package/` with the installer, guides and changelogs.
- `tools/`: `release_game.py` builds the zip, `buildgame.py` holds version, menu rows, keys and texts. After a change of `panel.as` or `hands.as` run `python3 tools/panel.py --compile` or `tools/hands.py --compile`.
- `shaders/`: `lens_core.hlsli` computes the picture, `gen.py` packs the values, `presets_src.json` holds the lenses, `harness/` renders without the game.
- `test/`: a simulated game in Lua. `game/`: the real test game and a menu player.
- Large data is not in git, all checkouts share `~/.local/share/cinema-lenses`.

```sh
shaders/build.sh game                         # about 95 s, in a new checkout and after a shader change
python3 tools/release_game.py                 # mod/out/CinemaLenses-<version>.zip
test/run.sh rules; test/run.sh random         # all tests, about two minutes
```

## Three ways to get hurt

1. **Testing in the user's own game.** Their Steam copy and saves are read-only. Run the game only through `game/rig.sh` and never save or send a crash report in it. It takes about 10 GB of memory, so ask first whether the computer is in use. Run games, builds, the harness and menu players one at a time. Always end with `rig.sh free`.
2. **Calling something that breaks the game.** `human:ForceMount` crashes it, `ActionMapManager.IsFilterEnabled` hangs it, `BlendTimeOfDay` silently destroys the weather stored in saves, `System.SetViewCameraFov` cuts the landscape off. Never call `human:InterruptDialogs` either. See the table at the end of `docs/game.md`.
3. **Trusting green tests about the picture.** White leaf outlines and hollow heads passed every test. A visible change is done only after you looked at full-resolution game screenshots and showed them to the user.

## Traps no check catches

- **Keys in a frozen scene** must sit above the fader of the game, or F3 at the end of a lesson hangs the game for good. Put every new F3 key into the map `cinema_lenses_still_move`.
- **Restoring values:** the game smooths many parameters and freezes them while time stands still. Use `M.SetExact`.
- **A new feature touches every state:** photo mode, running scene, frozen scene, picture frozen during play, play afterwards. Also R, T, another lens, F2, F4 and an ultrawide screen.
- **Only rows in `M.blurRows` may turn blur on.**
- **Number packing is almost full.** A seventh lens or a ninth ghost set means fewer steps elsewhere. Decide where first.
- **The script may have 200 local variables,** about a dozen are free. Put new things into tables.
- **New effects belong into the depth of field shader.** RainLightingFix replaces the last pass and they would vanish.
- **Parallel branches** have silently deleted lines in `lenses.lua.in` and broke a release. After a merge compare with both sides function by function and try the features together in the game.
- **A game update** can change shaders, the menu and the weather list, see "Game update" in `docs/game.md`.

## Release

1. The first change after a release raises `VERSION` in `tools/buildgame.py`. Update both changelogs and both guides in `mod/package/`, in plain words and including what does not work. Before the release update the version here and in `README.md`.
2. `shaders/build.sh game`, `python3 tools/release_game.py`, all tests and `test/install.sh`.
3. Go through the game checklist in `docs/testing.md`, including an install over the previous version next to RainLightingFix.
4. Store the zip in `~/.local/share/cinema-lenses/releases`, tag the commit `vX.Y.Z` and hand the zip to the user with a list of what was not tested.

"Send the zip" means build, test outside the game, send, and try it in the game afterwards. "No rush" means try it in the game first.

## Docs

Put game behaviour into `docs/game.md`, rules and decisions into `docs/behaviour.md`, image experiments, failed ones too, into `docs/image.md`. Same PR, and say whether you saw it in the game or only read it in code. Delete solved open points.

The repository is public. Code, comments, commits and docs are in English, player guides in Czech and English, the menu in all 16 languages of the game.
