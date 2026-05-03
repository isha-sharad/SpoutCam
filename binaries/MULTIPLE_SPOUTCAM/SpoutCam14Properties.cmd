@echo off
cd /d "%~dp0"
echo Opening SpoutCam14Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam14_64.ax,Configure
