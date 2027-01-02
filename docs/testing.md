# Building and testing

## Requirements

`python3`, `uv`, `lua5.1`, `luac5.1`, `luajit`, `wine`, `java`, `node`, `gamescope`, `ffmpeg`, GStreamer with PipeWire (scene recording), `pactl`, `unzip`, Pillow for the system Python, a Playwright browser in `~/.cache/ms-playwright`, and Steam with Proton Experimental.

The data is outside git in `~/.local/share/cinema-lenses` (move it with `CINEMA_LENSES_DATA`). The build also reads texts, menu and weather list from the test copy, so nothing builds without it.

| Folder | Content |
|---|---|
| `game/` | test copy of the game; on btrfs it shares space with the Steam copy (`cp --reflink`) |
| `compat/` | Proton environment with its own profile and saves |
| `orig/` | untouched 1.5.6 shader files to build from, `toolchain/build.py` checks their hash |
| `dxc/`, `ffdec/` | compilers for shaders and Flash |
| `captures/`, `stock/`, `baseline/` | captured scenes with depth, original shaders, released builds to compare with |
| `movies/` | the Ruffle player and game movies for showing the menu |
| `mods/` | RainLightingFix |
| `releases/` | every released zip since 1.2.2 and sample pictures |
| `zkusebni/` | unreleased trial zips built from main |
| `run/` | lock of the test game, logs, temporary files |

## Four layers of testing

From the cheapest. Each catches different bugs and none replaces the next.

### 1. Simulated game (`test/run.sh`)

`test/host.lua` imitates the game: keys, photo mode, dialogues, time. `rules` does 44 runs: the named tests in Czech and English, with and without HDR, plus the guides and all languages. `random` presses random keys. The tests read the finished script from `mod/out`, so run `python3 tools/release_game.py` first.

| Test | Guards |
|---|---|
| `flow` | scenes step by step: keys, blur states, wide shots, focus on faces, restored values. `EACH=1` lists the cases. |
| `probe`, `macro` | macro probe, slowed camera, body shapes, together with windows and a profile |
| `photo`, `keep`, `keyt`, `rows` | first opening of photo mode, memory of the rows, R and T, content of the tabs |
| `hands`, `grade`, `together` | windows by mouse, colour profile, both at once |
| `package` | guide and changelog are in the zip in Czech and English, list the same versions and start with the version of the mod |
| `languages` | every text in all 16 languages: nothing missing, left in English or translated from old English, keys and numbers match, the font has every glyph, the text fits. `WIDE=1` lists narrowed texts. |
| `gamepad` | Xbox and PlayStation in every state, through the real key maps of the game (`pads.lua`) |
| `repairs` | bugs found in the last check of 1.8.0, including the hang at the end of a lesson |

`test/install.sh` installs the built zip into small imitations of the game folder, through `INSTALL.bat` in wine and by hand as in way B of the guide, and compares the results: fifteen cases, half a minute. `test/run.sh` does not include it, run it before a release. If you change the steps in the guide, change `by_hand` in the test too.

The simulation does not know what the engine does. `random` with 400 steps fails with seeds 5 and 42 since 1.7.0; the default number of steps is fine.

### 2. The menu without the game (`game/movies/`)

The real menu movies in a browser, driven by the real script. In a new checkout run `python3 test/texts.py` first. Every player opens three browsers, so run them one after another.

```sh
python3 test/texts.py; python3 game/movies/site.py; mkdir -p game/out/menu; cd game/movies
node tabs.mjs ../out/menu Czech 3440 1440     # all tabs and their parts as pictures
node messages.mjs ../out/menu Czech 3440 1440 # help of the windows and the longest messages
node keys.mjs ../out/menu English 1920 1080   # key row in the three menus
node clicks.mjs                               # fast clicks
node pad.mjs ../out/menu Czech 1920 1080      # gamepad hints, Xbox and PlayStation
```

Always check Czech and English at 3440x1440 and 1920x1080. After a text change also German, Ukrainian and Japanese, the player uses the font of each language.

### 3. The picture without the game (`shaders/harness/`)

`shaders/build.sh harness`, once `shaders/baseline.sh v1.8.0` to compare with, then `shaders/harness/run.sh SCRIPT`. The scripts and their limits are listed in `docs/image.md`. Most important are `compare.py photo` and `compare.py look`: what must not change has to report "not bit-identical 0". `look_check.py`, `check_look.py` and `check_sheet.py` take over a minute.

### 4. The real game (`game/rig.sh`)

```sh
game/rig.sh install ~/.local/share/cinema-lenses/releases/CinemaLenses-1.7.0.zip mod/out/CinemaLenses-<version>.zip --rain
game/rig.sh take "probe test"
game/rig.sh run photo
game/rig.sh free
```

- `install` resets the game copy and installs the zips one after another with their own installer, like a player who updates. It adds a small mod through which the scripts talk to the game; `--clean` leaves it out. `--copy` only extracts the zips.
- `take` locks the game for this checkout, starts Steam, a silent audio output and the game in Czech, and loads the last save. 2 to 4 minutes, longer after an install. It refuses while the user's own game runs or less than 12 GB of memory is free, and cleans up after a failed start. `unlock` frees the lock of a deleted checkout (never tried).
- `free` really stops the game, restores profile and saves, and closes only the Steam that `take` started. Always call it.
- Never copy files into a running game.
- `GAME_ARGS="-lua_storedebug 1"` before `take` adds line numbers to script errors.

Scripts in `game/scenes/` use real keys and mouse; `lua("...")` from `game/lib/sc.py` is only for reading values and preparing a scene:

| Script | Walks through |
|---|---|
| `photo` | first opening, probe and back, game menu, play after photo mode |
| `dialogue` | a dialogue: F3, probe, F2 and F4 through every state, going on, play. Run it after `photo`. |
| `shots WHO COUNT` | cuts in a dialogue, running and frozen, with the sharpness of the face in numbers (`ttro_katerina`) |
| `cutscene` | a cutscene in the five blur states |
| `play` | keys during play, menu and inventory, leaving while dragging a window or flying |
| `gamepad [photo talk film play]` | the whole mod with only a virtual Xbox pad. The whole computer sees that pad. When the game runs, plug it in with `setsid python3 game/lib/pad.py &`; it stays until the game ends. |
| `still LENS NAME [full]` | a picture frozen during play, comparison with F4, a video of F3 on and off |
| `eye front`, `eye behind` | the probe flies to an eye, or to a head from behind |
| `fps NAME` | frames per second in one place, four rounds. Set `GR=240` before `take`, otherwise the cap is 60. Alternate the two versions you compare. |
| `install NAME` | whether lens, vignette and window draw after an install, and which paks the game opened |
| `release` | keys and pictures only, for a `--clean` install |

Pictures land in `game/out/raw`. `back()` has to report "everything as before". Repeated video recording (`film_`) sometimes crashes gamescope, not the game: do those scenes last and the rest in a new `take`.

## Never tested in the real game

Delete what you have tried.

- Languages other than Czech and English (only in the menu player). Where the message about missing shaders appears.
- HDR. A story cutscene with cuts, skipping it, or one that fades out after F3.
- Loading a save, leaving to the main menu or a crash during F3. Saving.
- Lockpicking and pickpocketing with blur completely off. Weather in a frozen cutscene.

## What to check in the game before a release

1. Photo mode: first opening (21 mm, no flares, halation or grid), every changed tab, a photo saved with E, T.
2. Dialogue: starts ultra subtle, close-up of a face, wide shot, F2 and F4 running and after F3, goes on without a flash.
3. Cutscene: the same, running and after F3.
4. F3 during play: fly to a face, to an object and to a person from behind, compare with F4.
5. Everything at once: probe, window, profile, flares and halation in one shot.
6. Play after each of these, also after leaving in the middle of something.
7. The other lenses next to the previous version in the same place.
8. Speed against the previous version, alternating.
9. Install by hand and with INSTALL, over the previous version, with and without RainLightingFix, Czech and English.

In every release an independent tester who did not write the change found a bug the author missed. Use one for bigger versions.
