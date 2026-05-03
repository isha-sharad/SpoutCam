@echo off
REM Launches the unified SpoutCam settings GUI (sender mapping for cams 1-16).
REM Uses pwsh 7 if available, falls back to Windows PowerShell 5.1.
REM No admin needed — all settings live under HKCU.

set "PWSH=C:\Program Files\PowerShell\7\pwsh.exe"
if not exist "%PWSH%" set "PWSH=powershell.exe"

"%PWSH%" -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0spoutcam_settings.ps1"
