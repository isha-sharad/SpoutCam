@echo off
cd /d "%~dp0"
echo Opening SpoutCam8Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam8_64.ax,Configure
