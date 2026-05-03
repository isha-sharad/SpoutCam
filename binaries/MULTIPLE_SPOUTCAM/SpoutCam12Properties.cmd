@echo off
cd /d "%~dp0"
echo Opening SpoutCam12Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam12_64.ax,Configure
