@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam5...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam5_64.ax" (
    echo Unregistering SpoutCam5 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam5_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam5_32.ax" (
    echo Unregistering SpoutCam5 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam5_32.ax"
)

echo SpoutCam5 unregistration complete!
pause
