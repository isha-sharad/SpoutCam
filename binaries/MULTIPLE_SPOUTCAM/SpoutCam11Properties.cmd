@echo off
cd /d "%~dp0"
echo Opening SpoutCam11Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam11_64.ax,Configure
