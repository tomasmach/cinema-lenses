CINEMA LENSES for Kingdom Come: Deliverance II (made for game version 1.5.6)
Film lenses for photo mode, cutscenes and dialogues. While you play the mod draws no lens and no
blur. In cutscenes and dialogues the lens is on from the start, but its blur is ultra subtle. F2
changes to the blur of the game there, a second press switches all blur off. F4 makes our lens
stronger. Saves are not touched.

The menu of the mod is in all 16 languages of the game and follows the language set there.
Czech guide: CinemaLenses-NAVOD.txt. What changed: CinemaLenses-CHANGELOG.txt.

INSTALL
There are two ways and both end the same. Pick the one you like:
A is the simple one, a small file does most of the work for you.
B is by hand, for everyone who does not want to run a file from somebody they do not know.

A. SIMPLE, WITH INSTALL.BAT
1. Close the game.
2. In Steam right-click the game > Manage > Browse local files. This opens the game folder. You know it
   by the folders Bin, Data and Engine.
3. Open the zip, select everything in it and copy it into the game folder. CinemaLenses-INSTALL.bat has
   to end up next to Bin, Data and Engine. If Windows asks to merge folders, agree.
4. In the same folder double-click CinemaLenses-INSTALL.bat and wait until it says "installed".
   If it says something else, do what it says and run it again.
5. Start the game and press F1, then M for the menu. The first start takes a few minutes longer.
What the file does: it deletes the shader cache, so that the game takes our lenses and not its own stored
effects. If you have Mods\mod_order.txt, it adds the mod to it. If you use Rain Lighting Fix, it copies
the one file both mods need. After an older version it cleans up. It does not touch your saves.
It is a plain text file. To read first what every part does, right-click it > Edit, or open it in
Notepad. There is more under INSTALL.BAT IN DETAIL below. If you do not trust it, that is fine, take
way B.

B. BY HAND
You copy two folders and delete one. You run nothing, and no file of the game is edited or overwritten.
1. Close the game.
   Why: it keeps its files open while it runs, and a change could crash it.
2. In Steam right-click the game > Manage > Browse local files.
   Why: this opens the game folder. You know it by the folders Bin, Data and Engine.
3. Copy the folders Mods and Engine from the zip into it. If Windows asks to merge folders, agree.
   Why: Mods\cinema_lenses is the mod itself, its menu, keys and texts.
   Engine\IPL_ShadersBin-part0.pak holds the lenses. The odd name is on purpose: the game looks for
   a file with this name in the folder Engine by itself. Do not rename it.
4. Only if the folder Mods already has a file mod_order.txt: open it in Notepad, add cinema_lenses on
   a new line and save. If you do not have the file, do not create it.
   Why: once that file exists, the game loads only the mods written in it.
5. Delete the shader cache. Press Win+R, paste this and press Enter:
   %USERPROFILE%\Saved Games\kingdomcome2\shaders
   In the window that opens delete the folder cache and nothing else. If it is not there, that is fine.
   Why: the game keeps its own picture effects there and prefers them to mods, so the lenses might not
   show. It builds the folder again, so the first start takes a few minutes longer.
   Do NOT delete the folder kingdomcome2\saves, those are your saves. profiles has your settings.
6. Only if you use the mod Rain Lighting Fix: copy one more file, see RAIN LIGHTING FIX below.
7. Start the game and press F1, then M for the menu.
If Windows does not find the folder of step 5, either the game has not run yet and there is nothing to
delete, or your Saved Games were moved. Then find kingdomcome2\shaders in them.
Leave Data\pak.cfg alone, the file other guides tell you to edit. This mod needs nothing in it.

UPDATE
A. With INSTALL.bat, from any older version: close the game, copy everything from the new zip over the
old files, agree to overwrite and run CinemaLenses-INSTALL.bat again. It also cleans up after version
1.8.0 or older.

B. By hand from version 1.8.1 or newer: close the game and copy the folders Mods and Engine from the new
zip over the old ones. Agree to overwrite. With Rain Lighting Fix copy its file again too, see below.
If the game folder has files CinemaLenses-* and the folder CinemaLenses-RainLightingFix, replace them too.
Why: these files belong together, the lenses do not work with parts of different versions.
The shader cache can stay. Delete it only if the lenses or windows do not show.

By hand from version 1.8.0 or older do this once as well, before you start the game:
1. In the folder Engine delete cinema_lenses_shaders.pak and cinema_lenses_rain.pak.
   Why: the old lenses would win over the new ones, and the mod would report a wrong version.
2. Delete the old files CinemaLenses-* in the game folder, or replace them with those from the new zip.
   Why: the old CinemaLenses-UNINSTALL.bat does not know the new files.
3. In Data\pak.cfg delete the lines engine\cinema_lenses_shaders.pak and engine\cinema_lenses_rain.pak
   in Notepad. Keep all other lines. Delete Data\pak.cfg.before_cinema_lenses too.
   Why: only to tidy up. The game skips lines without a file, and the other file is an old backup.
4. Delete the shader cache as in step 5 of way B.
   Why: it may hold picture effects compiled with the old version.

After an update of the game or after verifying its files in Steam there is nothing to repeat. If the
mod is gone, install it again. If the lenses misbehave after a bigger game update, wait for a
new version of the mod.
Only with Rain Lighting Fix: Steam puts the original Data\pak.cfg back, so the line of that mod is gone
and our windows would stop working. Add its line again as its own guide says and delete the shader
cache. INSTALL.bat does not add that line. If you use it, run it after you have added the line.

RAIN LIGHTING FIX
Both mods work together. They change the same picture effect though, so they need one more small file.
A. With INSTALL.bat: run it again after you add, update or remove Rain Lighting Fix. It does the rest.
B. By hand:
1. Copy IPL_ShadersBin-part1.pak from the folder CinemaLenses-RainLightingFix in the zip to Engine.
   Why: without it the game drops our windows and colour profiles. The rest works anyway.
2. Delete the shader cache as in step 5 of way B.
   Why: the game may have compiled that effect without us.
The match is made for version 1.0.2 of Rain Lighting Fix. With another version of it the lenses still
blur, but the windows, the colour profiles and the split tone may do nothing.
By hand, after you update it, delete the shader cache and try a window.
By hand, when you remove Rain Lighting Fix, delete IPL_ShadersBin-part1.pak again and the shader
cache too.
Without Rain Lighting Fix that file must not be in Engine, windows and colour profiles would stop working.

UNINSTALL
A. If you installed with INSTALL.bat: close the game and double-click CinemaLenses-UNINSTALL.bat in the
game folder. Then delete the files CinemaLenses-* that are left there.
B. By hand:
1. Close the game.
2. Delete the folder Mods\cinema_lenses, and in the folder Engine the files IPL_ShadersBin-part0.pak
   and, if it is there, IPL_ShadersBin-part1.pak.
   Why: the mod puts nothing else into the game. None of these files belongs to the game.
3. If you have Mods\mod_order.txt, delete the line cinema_lenses in it.
   Why: so that the list does not name a mod you no longer have.
4. If you extracted the whole zip into the game folder, delete the files CinemaLenses-* and the folder
   CinemaLenses-RainLightingFix too. After an older version also delete what UPDATE lists.
Your saves go on working, the mod has written nothing into them. The shader cache can stay.

INSTALL.BAT IN DETAIL
What INSTALL.bat does:
- checks that it is in the game folder and that the game is not running,
- cleans up after version 1.8.0 or older: its two lines in Data\pak.cfg, its backup and its two files
  in Engine,
- detects Rain Lighting Fix and copies or deletes IPL_ShadersBin-part1.pak to match,
- adds cinema_lenses to Mods\mod_order.txt if that file exists,
- deletes the shader cache. It reads from the Windows registry where your Saved Games are.
What it never does: it does not touch your saves or settings, downloads and sends nothing, installs
nothing into Windows, writes nothing to the registry, and needs no administrator rights as long as you
may write to the game folder.

KEYS
F1               Photo mode of the game. In a frozen scene it opens the menu of the mod.
M                In photo mode: the menu of the mod.
F2               Cutscenes and dialogues: blur of the game, then all blur off, and round again.
F4               Cutscenes and dialogues: strength of our lens, ultra subtle, subtle, full.
F3               Freezes a scene or the game and frees the camera. A second F3 goes on.
O                In the Windows tab: edits the windows by mouse without the menu.

QUICK START
Big oval bokeh:   Arcana 75, T2.1, a person 1.5 to 2 m from the camera, lights far behind.
Swirly bokeh:     Helios 44-2, T2.1, a person in the middle, leaves against the sky behind.
Swirly portrait:  Petzval 85, T2.4, the face in the middle, leaves or lights behind.
Barrel:           Arcana 32 with the focal length at 25 mm, T5.6, straight beams or a street.
Flares:           Arcana 32, flares on, a strong light against a dark background.
While the camera moves you see a faster preview, the full quality comes when it stops.

PHOTO MODE (F1)
The first time it starts with the Arcana 45 at T2.1 and 21 mm, focused on the face. Halation is at 0,
flares and the grid are off. After that it keeps your lens, flares, windows and colour profile until
you close the game. F2 and F4 do nothing here.
M opens the menu. It has seven tabs: Lens, Character, Flares, Windows, Picture, Light and Format.
Q and E          Previous and next tab, a click works too.
Arrows, mouse    Choose a row and change it. The wheel changes the chosen row.
Golden label     In Flares, Windows and Light this row picks which settings are shown below it.
R                Resets the open tab.
T                Resets everything in all tabs. In photo mode that is again the Arcana 45 at
                 21 mm, no halation, flares and grid off. Picture and Light return to the
                 values of the game. It remembers saturation, grain and the lights on the
                 character for the next photo until you reset them.
X                Hides the menu.
M or Esc         Closes the menu, M opens it again. A second Esc leaves photo mode.
E takes the picture only while the menu is closed or hidden.
A slider that starts at 100 is the real lens there, in Flares the chosen look. Lower is weaker,
higher is exaggerated.

Lens             Anamorphic: DZO Arcana 32, 45 and 75. Spherical: Helios 44-2 58 with a swirl
                 and Petzval 85 with a stronger one, a sharp centre and soft edges. Macro:
                 DZO X-Tract 18-28, more about it below.
Focal length     Photo mode starts at 21 mm, you can pick 8 to 135 mm. Another lens brings its
                 own focal length, "From lens" is the one of the real lens. After F3 that
                 choice is called "Default" and means the angle of the shot.
Aperture         T1.3 to T16. A lower number blurs more.
Focus            On the face nearest the centre, or on the centre when nobody is there. You can
                 also pick a point of the picture, a distance or infinity.
Camera speed     Slows moving and turning, in photo mode and after F3, with every lens: 100 is
                 the speed of the game, 2 the slowest. Shift stays faster. After F3 a slowed
                 camera starts and stops softly and gets slower still on the last 20 cm before
                 what is in the middle. Photo mode starts at once and does not move slower than
                 about 3 cm a second, turning does. A change counts from the next key press.
Light on the lens   A small lamp at the end of the lens, 0 is off.
Character        Shape of the bokeh, barrel distortion, chromatic aberration, vignette and
                 halation, a warm red edge around everything bright, as on film. It starts at 0.
Flares           Switch, look, intensity, colour and light sensitivity, below them streaks,
                 ghosts, glow and a flashlight that shines into the lens. Flares are off at
                 first. Use the switch, or change any of their rows and they switch on by
                 themselves. Helios, Petzval and the probe show flares only after you pick a
                 look or a colour or add the flashlight.
Picture          Exposure, white balance, contrast, saturation, sharpening and grain.
Colour profile   In the tab Picture. Ready looks for the whole picture: Teal & Orange, Warm film,
                 Golden hour, Cold winter, Nordic noir, Bleach bypass, Faded film, Candlelit
                 night, Day for night, and Black and white.
Profile strength 100 is the whole look, 0 none of it.
Split tone       To the right teal shadows and orange highlights, to the left warm shadows and
                 cool highlights. It works alone or together with a profile. Both are applied last,
                 over the flares and the windows, and need no lens. Without one only the vignette
                 and the chromatic aberration of the game come after them. Playing and running
                 scenes stay without them. The looks were made on a normal screen and have not
                 been tried in HDR.
Light            Time, weather, sun and three lights on the character. "Weather" changes the
                 sky, the light, fog and rain of the photo. "From the game" is the weather you
                 have, it comes back by itself when photo mode closes. "Lights on the character"
                 switches all three, "Torches and candles" the fires and lamps of the world.
Format           Aspect ratio, crop, grid and logo. The grid is off at first. Once you switch it on
                 it stays for later photos until you press T or close the game.
"No lens" shows the picture of the game. Focal length then replaces the field of view, and above
100 blur intensity, chromatic aberration and vignette add the effects of the game.

GAMEPAD
The buttons are those of Xbox, with PlayStation in brackets. The hints in the menu show yours.
Photo mode
View + Menu      Opens photo mode, as in the game without the mod. (touchpad + Options)
Menu             Opens and closes the settings. (Options)
D-pad            Up and down choose a row, left and right change it, holding repeats.
LB and RB        Previous and next tab. (L1 and R1)
Y                Resets the open tab, held it resets everything. (triangle)
X                Hides and shows the menu. (square)
A                Takes the photo, with the menu open too. The menu is not in the photo. (cross)
B                Closes the menu, a second press leaves photo mode. (circle)
Running cutscene or dialogue
X                Freezes the scene when you release the button. (square)
LB               The same as F2: blur of the game, all blur off. (L1)
RB               The same as F4: strength of our lens. (R1)
Frozen scene
Left stick       Flies the camera. Pressing the stick makes it faster until you let it go.
Right stick      Turns. Inverted axes follow the settings of the game.
LT and RT        Up and down, as in photo mode of the game. (L2 and R2)
D-pad up, down   Focuses further and nearer.
LB and RB        The same as F2 and F4. In the open menu they change the tab.
Menu or X        Opens and closes the menu with the same buttons as in photo mode, except that
                 there is no photo here. The camera flies with the menu open too.
B                Closes the menu, a second press lets the scene go on. (circle)
When you go from the keyboard to the gamepad in the menu of photo mode, the first press of A or Menu
only switches over, the second one works.
While you play the mod takes no button. So only the F3 key freezes the picture there, on a gamepad
use photo mode. Windows are dragged only by mouse, on a gamepad the rows in the Windows tab under
"Place and size" do the same.

MACRO
The DZO X-Tract 18-28 is a probe for coins, rings, eyes, the edge of a sword or an ant's view over a
table. Choosing it sets 24 mm, T8, focus on the centre and a camera speed of about 4. Another lens
brings back the aperture, focus and speed from before, except for a row you have moved yourself.
Every lens sets its own focal length, the row Focal length or T returns the 21 mm of the start.
You get closest after F3, where the camera stops only about a centimetre from things and eyes, and
some centimetres before hair, hats, helmets and clothes. The angle of the shot stays there. Outside a
dialogue you can pick 25 mm, in a dialogue leave it alone: with another focal length or zoom the
camera stops some 30 cm away, with wide ones even earlier. If it is closer already it steps back, and
returns with the angle of the shot unless you have moved it.
In photo mode (F1) the game keeps the camera further from walls, tables and people. A longer focal
length helps.
Only some millimetres are sharp, T11 and T16 give more. Distances of 2 to 10 cm belong to this lens
alone. Use them for flames, which the focus on the centre looks through.
Very close to an eye its white shows angular patches. The game itself draws them, some centimetres
further back they almost disappear.
In a frozen scene the blur of the probe follows only the aperture and the blur intensity. F4 does not
change it there, F2 works as always. Closer than about half a metre to something the blur stays on,
even when a whole body is visible behind it. A running cutscene or dialogue is almost sharp with the
probe, so go back to another lens for those. Windows, colour profile and the lamp work together with
it.

WINDOWS
Soft masks as in DaVinci Resolve, in the Windows tab, also without a lens. There are four and all
apply at once. Pick a window, then a shape or a ready look, then adjust its light and colour or its
place and size. "All windows" hides and returns all of them.
The outline in the picture can be dragged by mouse while the tab is open: inside it moves the window,
the edge and the dots change the size, the thin line is the end of the soft edge, the ring on the
stick turns it. Click another window to pick it. O does the same without the menu and shows its keys
on the screen. The outline is never in the photo.
The looks for a face place themselves on it once, when you choose them.
Windows stay for the next photo, R in this tab clears all four.

CUTSCENES AND DIALOGUES
The Arcana 45 is on from the start, ultra subtle. Scenes have their own settings, photos are not
changed. The focus is on the face the game itself keeps sharp, without one it is where the game
focuses.
F2               The first press gives the original blur of the game without our lens, the second
                 switches all blur off. After that it goes between these two.
F4               Strength of our lens: ultra subtle, subtle, full and round again. The game starts
                 at ultra subtle, so the first press gives subtle. After F2 it begins at ultra
                 subtle.
Both keys work in a running scene, in a frozen scene and while you play, where they choose what the
next scene will have. A message on the screen names the choice. It lasts until you close the game.
Off also takes away the blur the game itself makes, at once and while you play too. Only menus, lock
picking and pickpocketing keep it. Subtle blurs about half as much as full, ultra subtle about half
as much as subtle. Full blurs the background about as much as the game does.
Cutscenes that are finished videos stay as they are.

WIDE SHOTS
When more than about three quarters of a body is visible, the blur in a scene goes away by itself and
the whole picture is sharp, with our lens and with the blur of the game. Wide views without people
are sharp too. A shot of the head and chest or down to the waist has the blur you chose. Dark corners
and the look of the glass stay. In a frozen scene the picture you see decides, so zooming in brings
the blur back, and so does flying right up to what is in the middle. A key pressed in a wide shot
tells you that it stays sharp, except at off, where everything is. A face that something covers for a
moment keeps the blur of its close shot. When a cutscene begins with a wide shot, its first two
frames may still have the blur of the game.

FROZEN SCENE
F3 freezes a scene with its sound and frees the camera, F1 opens the menu and a second F3 goes on.
WASD moves, Space and C go up and down, Shift is faster, the mouse turns and the wheel focuses while
our lens is on. The camera flies at most 5 m away. Save the game before an important scene.
What you change in the menu stays for the running scene and for later ones. The row "Lens strength in
scenes" in the Lens tab has the same five choices as the keys: off, the blur of the game, ultra
subtle, subtle and full. R in that tab and T return it to ultra subtle.
Choosing a lens or changing the aperture, focus, blur intensity or bokeh there while the row is at
off or at the blur of the game sets it to ultra subtle, so that you see the change. All other rows,
such as windows, colour profile, light or weather, never switch the blur on. Distortion, aberration,
vignette, flares and halation belong to our lens, so they show once F4 has switched it on.
Lens, aperture, blur intensity, bokeh and vignette apply while a scene runs. Focal length, focus,
distortion, aberration, flares, halation, windows, colour profile and split tone apply only in the
frozen picture. The frozen picture starts exactly like the running one, so distortion, aberration,
flares and halation are off there until you change them.
The frozen menu also has the rows of the game, the weather too, except the three lights on the
character and the crop. All of them return with the second F3.
F3 works while you play as well. That picture shares the look of photo mode, but keeps the angle of
the game until you change the focal length. Only there F4 compares our lens, the blur of the game
and no blur, and F2 does nothing. Only the blur changes: vignette, aberration, distortion, windows
and colour profile stay in all three. If flares or halation are on, the first F4 only takes them
away, the next ones compare without them and the last one brings them back.

GOOD TO KNOW
Nothing is saved to the disk. After you close the game all settings of the mod start again.
HDR is not supported, the mod was made on a normal screen.
Photo mode with a lens is heavy on the graphics card.

The names of the lenses only say what inspired the look. This is a fan mod. It is not official and has
nothing to do with Warhorse Studios, PLAION or the makers of the lenses.
All code of the mod was written by AI.
