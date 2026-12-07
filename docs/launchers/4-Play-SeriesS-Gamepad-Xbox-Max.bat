@echo off
setlocal
title Larp - Series S (Xbox Gamepad, max CPU savings: tuned + 50%% crowd and traffic)
rem Needs a build with the crowd/traffic sliders (larpcity/larp#2563). Halving ambient
rem pedestrians and traffic cuts the title's own simulation work on a CPU-bound PC.
rem 0.5 rather than 50%%: a lone percent sign is eaten by cmd.
rem Tuned profile for a CPU-bound PC (6-core i5 class + RTX 40/50, 32 GB+ RAM).
rem The emulated title is CPU-bound on 6 cores (GPU ~55% busy at ~14 fps at a 60 cap):
rem a 30 fps cap with 2x DLSS frame generation paces far better than 60 + 4x.
set "LARP_ROOT=%~dp0"
if "%LARP_ROOT:~-1%"=="\" set "LARP_ROOT=%LARP_ROOT:~0,-1%"

if not exist "%LARP_ROOT%\game-dir.txt" (
    echo ERROR: game-dir.txt not found!
    echo Please run 1-Select-Game-Folder.bat first to choose your game folder.
    pause
    exit /b 1
)

rem game-dir.txt is UTF-8 (written by 1-Select-Game-Folder.bat): read it with code page 65001, then restore.
set "LARP_OLD_CP="
for /f "tokens=2 delims=:." %%c in ('chcp') do set /a "LARP_OLD_CP=%%c"
chcp 65001 >nul
set /p "LARP_GAME_DIR="<"%LARP_ROOT%\game-dir.txt"
if defined LARP_OLD_CP chcp %LARP_OLD_CP% >nul
set "LARP_GAME_DIR=%LARP_GAME_DIR:"=%"
if "%LARP_GAME_DIR:~-1%"=="\" set "LARP_GAME_DIR=%LARP_GAME_DIR:~0,-1%"
set "LARP_GAME_EXE=%LARP_GAME_DIR%\game_scarlett_master.exe"

if not exist "%LARP_GAME_EXE%" (
    echo ERROR: game_scarlett_master.exe not found at:
    echo   %LARP_GAME_EXE%
    echo Please re-run 1-Select-Game-Folder.bat and pick the correct folder.
    pause
    exit /b 1
)

if not exist "%LARP_ROOT%\cache" mkdir "%LARP_ROOT%\cache"
if not exist "%LARP_ROOT%\data" mkdir "%LARP_ROOT%\data"
if not exist "%LARP_ROOT%\logs" mkdir "%LARP_ROOT%\logs"
if not exist "%LARP_ROOT%\mods" mkdir "%LARP_ROOT%\mods"

set "LARP_CACHE_DIR=%LARP_ROOT%\cache"
set "LARP_DATA_DIR=%LARP_ROOT%\data"
set "LARP_DLSS_PATH=%LARP_ROOT%\bin\dlss"
set "LARP_FSR_PATH=%LARP_ROOT%\bin\fsr"
set "LARP_SHADER_REPLACE=%LARP_ROOT%\bin\shader-replace"
set "LARP_CONTROLS=pad"
set "LARP_PROMPTS=xbox"
set "LARP_KEYBOARD_DRIVING=0"
set "LARP_DISPLAY_MODE=borderless"
set "LARP_RESOLUTION=1440p"
set "LARP_FRAME_RATE=30"
set "LARP_UPSCALER=dlss"
set "LARP_UPSCALER_SCALE=quality"
set "LARP_FRAME_GENERATOR=dlss"
set "LARP_FRAME_GENERATION=2x"
set "LARP_REFLEX=on"
set "LARP_SKIP_INTRO=1"
set "LARP_CROWD_DENSITY=0.5"
set "LARP_TRAFFIC_DENSITY=0.5"

echo Starting Larp (Series S, Xbox Gamepad, max: 30 fps + DLSS Quality + 2x FG + Reflex + 50%% crowd/traffic)...
echo Game:     %LARP_GAME_DIR%
echo Mode:     Xbox Gamepad (A/B/X/Y prompts, mouse cursor free)
echo Data:     %LARP_DATA_DIR%
echo Cache:    %LARP_CACHE_DIR%
echo In-game:  F10 = Settings, F9 = Overlay, F7 = 1st-Person, Alt+Enter = Fullscreen
echo.

pushd "%LARP_ROOT%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$log = Join-Path (Join-Path $env:LARP_ROOT 'logs') ('larp-seriess-xbox-max-{0:yyyyMMdd-HHmmss}.log' -f (Get-Date)); Write-Host ('Log: ' + $log); & (Join-Path $env:LARP_ROOT 'bin\larp.exe') run $env:LARP_GAME_EXE --console series-s --execute 2>&1 | Tee-Object -LiteralPath $log; exit $LASTEXITCODE"
set "RC=%ERRORLEVEL%"
popd
if not "%RC%"=="0" pause
exit /b %RC%