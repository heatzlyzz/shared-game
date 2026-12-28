@echo off
rem Double-click to play The Un-Burglars.
title The Un-Burglars
cd /d "%~dp0"
set "GODOT="
for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_*") do for %%F in ("%%D\Godot_v4*_win64_console.exe") do set "GODOT=%%F"
if not defined GODOT for %%F in (godot.exe) do set "GODOT=%%~$PATH:F"
if not defined GODOT (
  echo Godot 4.8 was not found. Install it with:  winget install GodotEngine.GodotEngine
  pause
  exit /b 1
)
echo Getting the game ready. The first time takes about a minute...
"%GODOT%" --headless --path . --import >nul 2>&1
start "" "%GODOT:_console=%" --path . %*
