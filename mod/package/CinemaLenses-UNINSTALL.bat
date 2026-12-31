@echo off
rem Cinema Lenses: optional helper that removes the mod. The manual shows the same by hand.
rem It only works with files in this game folder. It never touches your saves or settings.
setlocal
cd /d "%~dp0"

rem 1. Is this the game folder, and is the game closed?
if not exist "Data\pak.cfg" goto wrong
tasklist /fi "imagename eq KingdomCome.exe" 2>nul | findstr /i /l /c:"KingdomCome.exe" >nul && goto running

rem 2. Take the lines of version 1.8.0 or older out of Data\pak.cfg. New versions have none there.
call :listed "Data\pak.cfg" || goto order
attrib -r "Data\pak.cfg"
if exist "Data\pak.cfg.new" del /f /q "Data\pak.cfg.new"
call :others || goto denied
move /y "Data\pak.cfg.new" "Data\pak.cfg" >nul || goto denied
call :listed "Data\pak.cfg" && goto denied

rem 3. Take the line cinema_lenses out of Mods\mod_order.txt, when that file exists.
:order
if exist "Mods\mod_order.txt" call :strip "Mods\mod_order.txt" "cinema_lenses" || goto denied

rem 4. Delete the files of the mod, also those of older versions.
if exist "Data\pak.cfg.before_cinema_lenses" del /f /q "Data\pak.cfg.before_cinema_lenses"
for %%F in (IPL_ShadersBin-part0.pak IPL_ShadersBin-part1.pak cinema_lenses_shaders.pak cinema_lenses_rain.pak) do if exist "Engine\%%F" del /f /q "Engine\%%F"
if exist "CinemaLenses-RainLightingFix" rmdir /s /q "CinemaLenses-RainLightingFix"
if exist "Mods\cinema_lenses" rmdir /s /q "Mods\cinema_lenses"
for %%F in (IPL_ShadersBin-part0.pak IPL_ShadersBin-part1.pak cinema_lenses_shaders.pak cinema_lenses_rain.pak) do if exist "Engine\%%F" goto denied
if exist "Mods\cinema_lenses" goto denied
echo.
echo   Cinema Lenses: odebrano. / removed.
echo.
pause
exit /b 0

rem Removes one whole line from a text file.
:strip
findstr /i /l /c:%2 %1 >nul || exit /b 0
attrib -r %1
if exist "%~1.new" del /f /q "%~1.new"
(for /f "usebackq delims=" %%L in (%1) do if /i not "%%L"==%2 echo(%%L)>"%~1.new"
if not exist "%~1.new" exit /b 1
move /y "%~1.new" %1 >nul
findstr /i /l /c:%2 %1 >nul && exit /b 1
exit /b 0

rem Messages for everything that can go wrong.
:running
echo   Hra bezi. Vypni ji a spust tenhle soubor znovu. / The game is running. Close it and run this file again.
pause
exit /b 1
:denied
if exist "Data\pak.cfg.new" del /f /q "Data\pak.cfg.new"
if exist "Data\pak.cfg.tmp" del /f /q "Data\pak.cfg.tmp"
echo   Do slozky hry nejde zapisovat. Spust soubor pravym tlacitkem jako spravce.
echo   The game folder is not writable. Right-click and run as administrator.
pause
exit /b 1
:wrong
echo   Tenhle soubor musi lezet ve slozce hry. / This file must be in the game folder.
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
