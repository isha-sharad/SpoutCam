@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam14...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam14_64.ax" (
    echo Unregistering SpoutCam14 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam14_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam14_32.ax" (
    echo Unregistering SpoutCam14 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam14_32.ax"
)

echo SpoutCam14 unregistration complete!
pause
