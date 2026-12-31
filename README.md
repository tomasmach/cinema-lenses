# Cinema Lenses

**A Kingdom Come: Deliverance II mod that puts film lenses into photo mode, cutscenes and dialogues.**

<img src="docs/readme/knight.jpg" width="100%" alt="One shot of a knight with a torch. On the left photo mode of the game, on the right the same shot with an anamorphic lens: the candles behind the knight melt into golden ovals.">

One shot, split in two: photo mode without a lens on the left, the DZO Arcana 45 with stronger blur, flares and halation on the right.

[Download](https://github.com/tomasmach/kcd2-cinema-lenses/releases/latest) · [Installation](#installation) · [Controls](#controls) · [More pictures](#more-pictures) · [What has not been tested](#what-has-been-tested-and-what-has-not) · [Full guide](mod/package/CinemaLenses-README.txt) · [Návod v češtině](mod/package/CinemaLenses-NAVOD.txt)

> [!NOTE]
> The latest release is **1.8.0**. Three things described here come with **1.8.1**, which is not out yet: gamepad support, the menu in all 16 languages of the game, and installation by hand. They are marked with (1.8.1). Both guides linked above already describe 1.8.1.

## What it does

The mod adds six lenses. Every picture in this part compares a shot without our lens and with it.

<table align="left"><tr><td width="412">
<img src="docs/readme/commander.jpg" width="384" alt="A man in front of a dark field with torches. With the lens every torch turns into a golden oval."><br>
<b>Anamorphic lenses</b><br>
DZO Arcana 32, 45 and 75 turn distant lights into ovals. Here the Arcana 45, T2.1, with stronger blur.
</td></tr></table>
<table align="left"><tr><td width="412">
<img src="docs/readme/marigold.jpg" width="384" alt="An orange marigold. With the lens the garden behind it turns into round soap bubbles."><br>
<b>Vintage lenses</b><br>
Helios 44-2 and Petzval 85 draw soap bubbles and swirls. Here the Helios, T1.5, Swirly bokeh 150.
</td></tr></table>
<br clear="all">

<table align="left"><tr><td width="412">
<img src="docs/readme/torch.jpg" width="384" alt="A man in armour with a torch at night. With the lens the torch makes long horizontal streaks and the night is teal."><br>
<b>Flares</b><br>
Streaks, ghosts and glow from strong lights. Here with the profile Teal &amp; Orange.
</td></tr></table>
<table align="left"><tr><td width="412">
<img src="docs/readme/eye.jpg" width="384" alt="A close-up of a human eye. With the lens the wall behind the face is blurred."><br>
<b>Macro probe</b><br>
The DZO X-Tract 18-28 goes close to coins, rings and eyes. Here two centimetres from an eye, after F3.
</td></tr></table>
<br clear="all">

<table align="left"><tr><td width="412">
<img src="docs/readme/lantern.jpg" width="384" alt="A woman beside a glowing lantern at night. The half with the lens is teal and the background is blurred."><br>
<b>Ten colour profiles and a split tone</b><br>
Warm film, Nordic noir, Day for night and more. Here Teal &amp; Orange on the right.
</td></tr></table>
<table align="left"><tr><td width="412">
<img src="docs/readme/dialogue.jpg" width="384" alt="A woman in a blue dress in a dialogue. On the left the blur of the game, on the right the lens with the Teal and Orange profile."><br>
<b>Frozen dialogues and cutscenes</b><br>
F3 frees the camera. Left the blur of the game, right our lens at full strength, Teal &amp; Orange.
</td></tr></table>
<br clear="all">

- **Photo mode with a lens from the start.** Press F1 and it is on. Aperture, focal length, focus, bokeh shape, barrel distortion, chromatic aberration, vignette, halation and flares all have their own settings.
- **Freeze a scene.** The game does not allow photo mode in dialogues and cutscenes. F3 stops the scene with its sound, frees the camera and gives you the same menu. Press F3 again and the scene goes on.
- **Lenses in running cutscenes and dialogues.** The lens is on there by default with a very light blur, and wide shots stay completely sharp. You can make it stronger, go back to the blur of the game, or turn all blur off.
- **Power windows.** Four soft masks that brighten a face or darken a background. You drag them by mouse right in the picture.
- **Weather for your photo.** Clear, fog, rain or storm. The weather of your game comes back when you leave.

While you play, the mod draws no lens, blur or flares. It writes nothing into your saves. Its settings last until you close the game.

## Installation

You need Kingdom Come: Deliverance II on PC, version 1.5.6. Other versions are not tested. No other mod is needed. Do not use a mod manager, it may not handle the `Engine` folder.

[Download the zip of the latest release](https://github.com/tomasmach/kcd2-cinema-lenses/releases/latest), now `CinemaLenses-1.8.0.zip`. The "Source code" files on that page and the green Code button give you something else, which does not work in the game.

There are two ways and both end the same.

### A. Simple, with INSTALL.bat

1. Close the game and open its folder. In Steam: right-click the game > Manage > Browse local files.
2. Open the zip, select everything in it and copy it into the game folder. `CinemaLenses-INSTALL.bat` has to end up next to `Bin`, `Data` and `Engine`. If Windows asks to merge folders, agree.
3. Double-click `CinemaLenses-INSTALL.bat` in the same folder and wait until it says "installed". If it says something else, do what it says and run it again.
4. Start the game. The first start takes a few minutes longer. Press F1 for photo mode and M for the menu.

The file deletes the shader cache, so that the game takes our lenses and not its own stored effects. It adds the mod to `Mods\mod_order.txt` if you have that file, and it sets the mod up for Rain Lighting Fix if you use it. In 1.8.0 it also adds the mod to `Data\pak.cfg` and keeps a backup of that file. It does not touch your saves. It is a plain text file, so you can open it in Notepad and read it first.

### B. By hand (1.8.1)

For everyone who does not want to run a file from somebody they do not know. You copy two folders and delete one. You run nothing and you edit no file of the game. This does not work with the 1.8.0 zip, that one needs INSTALL.bat.

1. Close the game and open its folder. In Steam: right-click the game > Manage > Browse local files.
2. Copy the folders `Mods` and `Engine` from the zip into it, next to `Bin` and `Data`. If Windows asks to merge folders, agree. `Mods` holds the mod itself, `Engine` holds the lenses. Do not rename the file in `Engine`, the game looks for that name.
3. Only if you already have the file `Mods\mod_order.txt`: add the line `cinema_lenses` to it. The game loads only the mods written there. If you do not have the file, do not create it.
4. Delete the shader cache. Press Win+R, paste `%USERPROFILE%\Saved Games\kingdomcome2\shaders`, press Enter and delete the folder `cache`. The game prefers what it has stored there, so the lenses might not show. It builds the folder again. If the folder is not there, that is fine. If your Saved Games were moved, look for `kingdomcome2` there. Leave the folder `saves` alone.
5. Only if you use Rain Lighting Fix: copy `IPL_ShadersBin-part1.pak` from the folder `CinemaLenses-RainLightingFix` in the zip into `Engine`. Without it the game drops the power windows and colour profiles of this mod.
6. Start the game. The first start takes a few minutes longer. Press F1 for photo mode and M for the menu.

<details>
<summary><b>Update</b></summary>

**With INSTALL.bat**, from any older version: close the game, copy everything from the new zip over the old files, agree to overwrite and run the file again.

**By hand (1.8.1):** close the game and copy both folders from the new zip over the old ones, and the Rain Lighting Fix file too if you use it. From 1.8.0 or older two old files have to go first, see UPDATE in the [guide](mod/package/CinemaLenses-README.txt).

**After a game update or after verifying the files in Steam:** with 1.8.0 run INSTALL.bat again. From 1.8.1 there is nothing to repeat for this mod, and if it is gone, install it again. With Rain Lighting Fix, verifying the files removes the line of that mod from `Data\pak.cfg`. Add it again as its own guide says before you run INSTALL.bat, or, if you installed by hand, before you delete the shader cache. After a bigger game update the mod may need an update too.

**Lenses or windows do not show?** With INSTALL.bat run it again. By hand, close the game and delete the shader cache again.

</details>

<details>
<summary><b>Uninstall</b></summary>

**With INSTALL.bat:** close the game, run `CinemaLenses-UNINSTALL.bat` in the game folder and then delete the files `CinemaLenses-*` that are left.

**By hand (1.8.1):** close the game, delete the folder `Mods\cinema_lenses`, the file `Engine\IPL_ShadersBin-part0.pak` and, if it is there, `Engine\IPL_ShadersBin-part1.pak`. If you have `Mods\mod_order.txt`, remove the line `cinema_lenses` from it. If the game folder has files `CinemaLenses-*` and the folder `CinemaLenses-RainLightingFix`, delete them too.

Your saves go on working.

</details>

<details>
<summary><b>Together with other mods</b></summary>

- [Rain Lighting Fix](https://www.nexusmods.com/kingdomcomedeliverance2/mods/2077) by Khena123 works together with this mod. It is matched to version 1.0.2. With another version the lenses still work, but the windows and colour profiles may do nothing. When you add, update or remove it later, run INSTALL.bat again. By hand, follow the part RAIN LIGHTING FIX in the [guide](mod/package/CinemaLenses-README.txt).
- Mods that change the photo mode menu or the depth of field and full-screen shaders of the game will most likely clash with this one.

</details>

## Controls

### Keyboard and mouse

| Key | What it does |
|---|---|
| **F1** | Photo mode. In a frozen scene it opens the menu of the mod. |
| **M** | The menu of the mod in photo mode. |
| **F2** | In cutscenes and dialogues: the blur of the game, then no blur at all, and round again. |
| **F3** | Freezes a scene or the game and frees the camera. Press it again to go on. |
| **F4** | In cutscenes and dialogues: strength of the lens, ultra subtle, subtle, full. |
| **Q**, **E** | In the menu: previous and next tab. |
| **Arrows**, **mouse** | In the menu: choose a row and change it. |
| **R**, **T** | In the menu: reset the open tab, reset everything. |
| **X** | In the menu: hides it. |
| **Esc** | Closes the menu. In photo mode a second press leaves it. |
| **O** | In the Windows tab: edit the windows by mouse without the menu. |
| **E** | Takes the photo in photo mode, but only while the menu is closed or hidden. |

In a frozen scene WASD moves the camera, Space and C go up and down, Shift is faster, the mouse turns and the wheel focuses.

### Gamepad (1.8.1)

The hints in the menu show the buttons of whatever you are using, Xbox or PlayStation.

| Xbox | PlayStation | Photo mode | Running scene | Frozen scene |
|---|---|---|---|---|
| **View + Menu** | touchpad + Options | Opens photo mode | | |
| **Menu** | Options | Opens and closes the menu | | Opens and closes the menu |
| **X** | square | Hides and shows the menu | Freezes the scene | Opens and closes the menu |
| **LB**, **RB** | L1, R1 | Previous and next tab | Same as F2 and F4 | Same as F2 and F4, tabs in the menu |
| **D-pad** | D-pad | Rows and their values | | Focus, in the menu rows and values |
| **Y** | triangle | Resets the tab, held everything | | The same in the menu |
| **A** | cross | Takes the photo | | |
| **B** | circle | Closes the menu, then photo mode | | Closes the menu, then the scene goes on |
| **Sticks**, **LT**, **RT** | sticks, L2, R2 | Camera of the game | | Fly, turn, up and down |

While you play the mod takes no button, so only the F3 key freezes the picture there. Windows are dragged only by mouse, on a gamepad the rows under "Place and size" do the same.

### The menu

<img src="docs/readme/menu.jpg" width="100%" alt="The menu of the mod over a picture in photo mode, with the tabs Lens, Character, Flares, Windows, Picture, Light and Format.">

Everything is in one menu with seven tabs. In 1.8.0 it is in English and Czech, from 1.8.1 in all 16 languages of the game.

## More pictures

<table align="left"><tr><td width="412">
<img src="docs/readme/hunter.jpg" width="384" alt="Portrait of an old hunter. With the lens the yard behind him is blurred and the colours are warmer."><br>
<b>Portrait</b><br>
DZO Arcana 75, T2.1, 75 mm, profile Warm film
</td></tr></table>
<table align="left"><tr><td width="412">
<img src="docs/readme/market.jpg" width="384" alt="A man in a busy street. With the lens only he is sharp and the street behind him is blurred."><br>
<b>One face in a busy street</b><br>
DZO Arcana 75, T2.1, 65 mm, profile Warm film
</td></tr></table>
<br clear="all">

<table align="left"><tr><td width="412">
<img src="docs/readme/abbey-sunset.jpg" width="384" alt="A knight in a field below an abbey at sunset. The half with the lens has a flare and golden colours."><br>
<b>Sunset</b><br>
DZO Arcana 45, T4, flares, profile Golden hour
</td></tr></table>
<table align="left"><tr><td width="412">
<img src="docs/readme/candles.jpg" width="384" alt="A woman in a room lit by candles. With the lens the candlestick behind her melts into soft discs."><br>
<b>Candlelight</b><br>
Petzval 85, T2.4, 75 mm, Swirly bokeh 150
</td></tr></table>
<br clear="all">

All pictures on this page were taken in the game with version 1.8.0. "Before" is photo mode without a lens. For the eye it is a frozen scene without a lens, for the dialogue the blur of the game itself.

## Good to know

- Photo mode with a lens is heavy on the graphics card. On the test PC it ran at about 26 fps in 3440x1440. While the camera moves you see a faster preview.
- In a running scene you get only the blur and the dark corners. Distortion, flares, halation, windows and colour profiles work in photo mode and in a frozen picture.
- Turning all blur off with F2 also removes the blur the game itself makes while you play.
- HDR is not supported. The lenses and colour profiles were made on a normal screen.
- Now and then the M key does not close the menu in photo mode. Press it again.

## What has been tested and what has not

Version 1.8.0 was tested in game 1.5.6 on Linux (Proton) with an AMD card: photo mode, dialogues, short cutscenes, the frozen scene and playing afterwards, also together with Rain Lighting Fix, although it did not rain during that test.

For 1.8.1, installation by hand was checked in photo mode on the same PC, with and without Rain Lighting Fix. The gamepad was tried in the game with a virtual Xbox controller in photo mode, a dialogue, a short cutscene and a frozen scene.

Not tested, among other things:

- **Windows.** Earlier versions have been used on Windows with an NVIDIA card, but there is no confirmed result for 1.8.0 or 1.8.1. INSTALL.bat ran only in Wine on Linux.
- **A real gamepad in hand.** The PlayStation layout was tried only in a simulation outside the game.
- **Long story cutscenes** and skipping them.
- **HDR.**
- **Loading a save or quitting to the main menu** while a scene is frozen.
- **Lock picking and pickpocketing** with all blur turned off.
- **The menu in languages other than English and Czech** was checked only outside the game.
- **Other photo mode or camera mods.**

If something looks wrong, [open an issue](https://github.com/tomasmach/kcd2-cinema-lenses/issues) with your version of the mod, your graphics card and what you did.

## AI disclosure

All of the code in this mod was written by AI: the shaders, the scripts, the menu and the texts in it. The guide and this page were written with AI too. People decided what the mod should do and how it should look. The pictures on this page are real screenshots from the game, none of them are generated by AI.

## Not official

This is a free fan mod. It is not official and has nothing to do with Warhorse Studios or PLAION. It also has nothing to do with DZO or any other maker of the lenses. Their names only say which real glass inspired the look. The zip and this repository contain modified versions of a few shader and photo mode files of the game, which belong to their owners.

## For developers

| Folder | What is in it |
|---|---|
| `mod/` | Lua scripts, menu texts, and the installer and guides that go into the zip |
| `shaders/` | the lens shaders, their presets, and tools that render them outside the game |
| `tools/` | scripts that build the menu and the zip |
| `test/`, `game/` | a simulated game for quick tests, and scripts that drive a separate test copy of the real one |
| `docs/` | how the mod and the game behave, in Czech. Start with [AGENTS.md](AGENTS.md). |

```sh
shaders/build.sh game            # compile the shaders
python3 tools/release_game.py    # build the zip into mod/out/
test/run.sh rules                # run the named tests outside the game
```

The build also needs unmodified files of the game and compilers that are not in this repository. They are listed in [docs/testovani.md](docs/testovani.md).
