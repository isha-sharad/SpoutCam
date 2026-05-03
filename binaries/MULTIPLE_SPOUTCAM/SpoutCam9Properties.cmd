@echo off
cd /d "%~dp0"
echo Opening SpoutCam9Properties...
START "" "%SystemRoot%\System32undll32.exe" SpoutCam9_64.ax,Configure
