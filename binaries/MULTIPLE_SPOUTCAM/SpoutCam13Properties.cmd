@echo off
cd /d "%~dp0"
echo Opening SpoutCam13Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam13_64.ax,Configure
