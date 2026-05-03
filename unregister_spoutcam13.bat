@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam13...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam13_64.ax" (
    echo Unregistering SpoutCam13 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam13_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam13_32.ax" (
    echo Unregistering SpoutCam13 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam13_32.ax"
)

echo SpoutCam13 unregistration complete!
pause
