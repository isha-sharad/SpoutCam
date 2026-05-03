@echo off
cd /d "%~dp0"
echo Opening SpoutCam7Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam7_64.ax,Configure
