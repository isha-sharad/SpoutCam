@echo off
REM Wrapper for make_release.ps1. Uses pwsh 7 if available, else 5.1.
REM Pass through any args (e.g. -Version v1.2.3).

set "PWSH=C:\Program Files\PowerShell\7\pwsh.exe"
if not exist "%PWSH%" set "PWSH=powershell.exe"

"%PWSH%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0make_release.ps1" %*
