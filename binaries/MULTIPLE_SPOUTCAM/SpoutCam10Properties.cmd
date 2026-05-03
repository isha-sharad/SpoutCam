@echo off
cd /d "%~dp0"
echo Opening SpoutCam10Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam10_64.ax,Configure
