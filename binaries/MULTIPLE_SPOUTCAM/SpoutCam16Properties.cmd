@echo off
cd /d "%~dp0"
echo Opening SpoutCam16Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam16_64.ax,Configure
