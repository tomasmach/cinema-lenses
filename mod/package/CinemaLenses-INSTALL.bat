@echo off
rem Cinema Lenses: optional helper for the installation. You do not need it, the manual shows the same by hand.
rem You can read all of it here. It only works with files in this game folder, and in some cases it deletes the
rem shader cache of the game, which the game builds again. It downloads nothing, asks for no administrator rights,
rem does not write to the registry and never touches your saves.
setlocal
cd /d "%~dp0"

rem 1. Is this the game folder, and is the mod extracted here?
if not exist "Data\pak.cfg" goto wrong
if not exist "Engine\IPL_ShadersBin-part0.pak" goto wrong
if not exist "Mods\cinema_lenses\mod.manifest" goto wrong

rem 2. Stop when the game is running, its files must not change then.
tasklist /fi "imagename eq KingdomCome.exe" 2>nul | find /i "KingdomCome.exe" >nul && goto running
set "CLEAR="

rem 3. Clean up after version 1.8.0 or older: its lines in Data\pak.cfg, its backup of that file and its two files.
rem    New versions do not need any line in pak.cfg.
if exist "Engine\cinema_lenses_shaders.pak" set "CLEAR=1"
call :listed "Data\pak.cfg" || goto oldfiles
set "CLEAR=1"
attrib -r "Data\pak.cfg"
if exist "Data\pak.cfg.new" del /f /q "Data\pak.cfg.new"
call :others || goto denied
move /y "Data\pak.cfg.new" "Data\pak.cfg" >nul || goto denied
call :listed "Data\pak.cfg" && goto denied
:oldfiles
if exist "Data\pak.cfg.before_cinema_lenses" del /f /q "Data\pak.cfg.before_cinema_lenses"
if exist "Engine\cinema_lenses_shaders.pak" del /f /q "Engine\cinema_lenses_shaders.pak"
if exist "Engine\cinema_lenses_rain.pak" del /f /q "Engine\cinema_lenses_rain.pak"
if exist "Engine\cinema_lenses_shaders.pak" goto denied
if exist "Engine\cinema_lenses_rain.pak" goto denied

rem 4. The mod RainLightingFix needs one more small file. Copy it when pak.cfg lists that mod, remove it when not.
set "RAIN="
for /f "usebackq tokens=1" %%P in ("Data\pak.cfg") do for /f "delims=!" %%R in ("%%~P") do if /i "%%~nxR"=="RainLightingFix.pak" if exist "%%~R" set "RAIN=1"
if defined RAIN goto rain
if not exist "Engine\IPL_ShadersBin-part1.pak" goto order
set "CLEAR=1"
del /f /q "Engine\IPL_ShadersBin-part1.pak"
if exist "Engine\IPL_ShadersBin-part1.pak" goto denied
goto order
:rain
if not exist "CinemaLenses-RainLightingFix\IPL_ShadersBin-part1.pak" goto wrong
if not exist "Engine\IPL_ShadersBin-part1.pak" set "CLEAR=1"
if exist "Engine\IPL_ShadersBin-part1.pak" attrib -r "Engine\IPL_ShadersBin-part1.pak"
copy /y "CinemaLenses-RainLightingFix\IPL_ShadersBin-part1.pak" "Engine\IPL_ShadersBin-part1.pak" >nul || goto denied

rem 5. Mods\mod_order.txt is optional. When it exists, the game loads only the mods listed there, so add one line.
:order
if not exist "Mods\mod_order.txt" goto cache
findstr /i /l /c:"cinema_lenses" "Mods\mod_order.txt" >nul && goto cache
attrib -r "Mods\mod_order.txt"
(echo.&echo cinema_lenses)>>"Mods\mod_order.txt"
findstr /i /l /c:"cinema_lenses" "Mods\mod_order.txt" >nul || goto denied

rem 6. Only after an old version or a change of RainLightingFix: delete the folder Saved Games\kingdomcome2\shaders\cache.
rem    It holds nothing but shaders the game has compiled, and old ones could hide the new. The saves are in another folder.
:cache
if not defined CLEAR goto finished
set "SAVED="
for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v "{4C5C32FF-BB9D-43B0-B5B4-2D72E54EAAA4}" 2^>nul ^| find "REG_"') do call set "SAVED=%%b"
if not defined SAVED set "SAVED=%USERPROFILE%\Saved Games"
if not exist "%SAVED%\*" goto unknown
if exist "%SAVED%\kingdomcome2\shaders\cache\d3d12" rmdir /s /q "%SAVED%\kingdomcome2\shaders\cache"
if exist "%SAVED%\kingdomcome2\shaders\cache\d3d12" goto locked
echo.
echo   Prvni start hry bude o par minut delsi, hra si znovu pripravi obraz.
echo   The first start takes a few minutes longer, the game prepares its shaders again.
:finished
echo.
echo   Cinema Lenses: hotovo. Spust hru a ve hre stiskni F1.
echo   Cinema Lenses: installed. Start the game and press F1.
echo.
pause
exit /b 0

rem Messages for everything that can go wrong.
:running
echo.
echo   Nejdriv vypni hru a pak me spust znovu.
echo   Close the game first, then run me again.
echo.
pause
exit /b 1
:unknown
echo.
echo   Mod je nainstalovany, ale nenasel jsem slozku Ulozene hry (Saved Games).
echo   Smaz v ni rucne slozku kingdomcome2\shaders\cache, jinak se objektivy nemusi ukazat. Slozku saves nech byt.
echo   Installed, but the Saved Games folder was not found.
echo   Delete kingdomcome2\shaders\cache in it by hand, or the lenses may not show. Keep the folder saves.
echo.
pause
exit /b 1
:locked
echo.
echo   Nejde smazat slozka "%SAVED%\kingdomcome2\shaders\cache". Vypni hru a smaz ji rucne (slozku saves nech byt).
echo   Cannot delete the folder above. Close the game and delete it by hand (keep the folder saves).
echo.
pause
exit /b 1
:wrong
echo.
echo   Tenhle soubor musi lezet ve slozce hry (vedle slozek Bin, Data a Engine) i se vsim ostatnim ze zipu.
echo   This file must be in the game folder (next to Bin, Data and Engine), with everything else from the zip.
echo.
pause
exit /b 1
:denied
if exist "Data\pak.cfg.new" del /f /q "Data\pak.cfg.new"
if exist "Data\pak.cfg.tmp" del /f /q "Data\pak.cfg.tmp"
echo.
echo   Do slozky hry nejde zapisovat. Spust soubor pravym tlacitkem jako spravce.
echo   The game folder is not writable. Right-click and run as administrator.
echo.
pause
exit /b 1

rem Is one of the two lines of version 1.8.0 or older in this file?
:listed
for /f "usebackq tokens=1" %%P in (%1) do (
if /i "%%~P"=="engine\cinema_lenses_shaders.pak" exit /b 0
if /i "%%~P"=="engine\cinema_lenses_rain.pak" exit /b 0
)
exit /b 1

rem Writes Data\pak.cfg.new: all lines of pak.cfg except those two. The long way below is for a file with unusual line ends.
rem The result only counts when the lines of the game itself are still in it.
:others
findstr /v /i /r /c:"^ *engine.cinema_lenses_shaders.pak" /c:"^ *engine.cinema_lenses_rain.pak" "Data\pak.cfg" >"Data\pak.cfg.new" 2>nul
call :complete && exit /b 0
copy /y "Data\pak.cfg" "Data\pak.cfg.tmp" >nul || exit /b 1
(echo :end:)>>"Data\pak.cfg.tmp"
setlocal enabledelayedexpansion
set "STOP="
(for /l %%N in (1,1,2000) do if not defined STOP (
set "LINE="
set /p "LINE="
if "!LINE:~-5!"==":end:" (
set "STOP=1"
set "LINE=!LINE:~0,-5!"
)
set "SKIP="
for /f "tokens=1" %%P in ("!LINE!") do (
if /i "%%~P"=="engine\cinema_lenses_shaders.pak" set "SKIP=1"
if /i "%%~P"=="engine\cinema_lenses_rain.pak" set "SKIP=1"
)
if defined STOP if not defined LINE set "SKIP=1"
if not defined SKIP echo(!LINE!
))<"Data\pak.cfg.tmp" >"Data\pak.cfg.new"
del /f /q "Data\pak.cfg.tmp"
if not defined STOP exit /b 1
:complete
findstr /i /l /c:"engine\shaders.pak" "Data\pak.cfg.new" >nul 2>nul || exit /b 1
call :listed "Data\pak.cfg.new" && exit /b 1
exit /b 0
