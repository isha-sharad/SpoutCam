@echo off
cd /d "%~dp0"
echo Opening SpoutCam5Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam5_64.ax,Configure
