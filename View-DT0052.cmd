@echo off
setlocal
set "engine=D:\godot\Godot_v4.7.2-stable_win64.exe"
if not exist "%engine%" set "engine=godot"
"%engine%" --headless --path "%~dp0dt001" --import || exit /b 1
"%engine%" --path "%~dp0dt001" res://scenes/MotionLab.tscn %*
