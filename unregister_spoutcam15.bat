@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam15...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam15_64.ax" (
    echo Unregistering SpoutCam15 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam15_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam15_32.ax" (
    echo Unregistering SpoutCam15 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam15_32.ax"
)

echo SpoutCam15 unregistration complete!
pause
