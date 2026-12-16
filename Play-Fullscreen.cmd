@echo off
setlocal
set "engine=D:\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe"
if not exist "%engine%" set "engine=godot"
"%engine%" --path "%~dp0." -- --wide
