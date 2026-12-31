@echo off
setlocal
cd /d "%~dp0"
if not exist "Data\pak.cfg" goto wrong
if not exist "Engine\cinema_lenses_shaders.pak" goto wrong
if not exist "Mods\cinema_lenses\mod.manifest" goto wrong
tasklist /fi "imagename eq KingdomCome.exe" 2>nul | find /i "KingdomCome.exe" >nul && goto running
call :check "Data\pak.cfg" && goto done
set "WITHRAIN=%RAIN%"
set "PRESENT=%MAIN%"
set "APPEND=1"
if defined MAIN if not defined LAST set "APPEND="
if defined EXTRA set "APPEND="
if defined BAD set "APPEND="
if not defined APPEND set "PRESENT="
attrib -r "Data\pak.cfg"
if defined MAIN goto build
if exist "Data\pak.cfg.before_cinema_lenses" attrib -r "Data\pak.cfg.before_cinema_lenses"
copy /y "Data\pak.cfg" "Data\pak.cfg.before_cinema_lenses" >nul || goto denied
:build
call :compose || call :compose newline || goto denied
move /y "Data\pak.cfg.new" "Data\pak.cfg" >nul || goto denied
call :check "Data\pak.cfg" || goto denied
:done
if not exist "Mods\mod_order.txt" goto cache
findstr /i /l /c:"cinema_lenses" "Mods\mod_order.txt" >nul && goto cache
attrib -r "Mods\mod_order.txt"
(echo.&echo cinema_lenses)>>"Mods\mod_order.txt"
findstr /i /l /c:"cinema_lenses" "Mods\mod_order.txt" >nul || goto denied
:cache
set "SAVED="
for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v "{4C5C32FF-BB9D-43B0-B5B4-2D72E54EAAA4}" 2^>nul ^| find "REG_"') do call set "SAVED=%%b"
if not defined SAVED set "SAVED=%USERPROFILE%\Saved Games"
if not exist "%SAVED%\*" goto unknown
if exist "%SAVED%\kingdomcome2\shaders\cache\d3d12" rmdir /s /q "%SAVED%\kingdomcome2\shaders\cache"
if exist "%SAVED%\kingdomcome2\shaders\cache\d3d12" goto locked
echo.
echo   Cinema Lenses: hotovo. Spust hru a ve hre stiskni F1.
echo   Cinema Lenses: installed. Start the game and press F1.
echo   Prvni start hry bude o par minut delsi, hra si znovu pripravi obraz.
echo   The first start takes a few minutes longer, the game prepares its shaders again.
echo.
pause
exit /b 0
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
echo   Tenhle soubor musi lezet ve slozce hry (vedle slozek Bin, Data a Engine).
echo   This file must be in the game folder (next to Bin, Data and Engine).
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
:check
set "RAIN="
set "MAIN="
set "EXTRA="
set "LAST="
set "BAD="
for /f "usebackq tokens=1" %%P in (%1) do (
for /f "delims=!" %%R in ("%%~P") do if /i "%%~nxR"=="RainLightingFix.pak" if exist "%%~R" (
set "RAIN=1"
if defined MAIN set "BAD=1"
)
if /i "%%~P"=="engine\cinema_lenses_rain.pak" if defined LAST (set "EXTRA=1") else set "BAD=1"
set "LAST="
if /i "%%~P"=="engine\cinema_lenses_shaders.pak" (
if defined MAIN set "BAD=1"
set "MAIN=1"
set "LAST=1"
)
)
if not exist "Engine\cinema_lenses_rain.pak" set "RAIN="
if not defined MAIN exit /b 1
if defined BAD exit /b 1
if defined RAIN if not defined EXTRA exit /b 1
if defined EXTRA if not defined RAIN exit /b 1
exit /b 0
:compose
if exist "Data\pak.cfg.new" del /f /q "Data\pak.cfg.new"
if defined APPEND (copy /y "Data\pak.cfg" "Data\pak.cfg.new" >nul || exit /b 1) else (call :others || exit /b 1)
if "%~1"=="newline" (echo.)>>"Data\pak.cfg.new"
if not defined PRESENT (echo engine\cinema_lenses_shaders.pak)>>"Data\pak.cfg.new"
if defined WITHRAIN (echo engine\cinema_lenses_rain.pak)>>"Data\pak.cfg.new"
call :check "Data\pak.cfg.new" || exit /b 1
exit /b 0
:listed
for /f "usebackq tokens=1" %%P in (%1) do (
if /i "%%~P"=="engine\cinema_lenses_shaders.pak" exit /b 0
if /i "%%~P"=="engine\cinema_lenses_rain.pak" exit /b 0
)
exit /b 1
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
