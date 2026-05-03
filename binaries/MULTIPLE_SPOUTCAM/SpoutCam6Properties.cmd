@echo off
cd /d "%~dp0"
echo Opening SpoutCam6Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam6_64.ax,Configure
