@echo off
cd /d "%~dp0"
echo Opening SpoutCam15Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam15_64.ax,Configure
