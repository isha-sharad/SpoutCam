@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam6...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam6_64.ax" (
    echo Unregistering SpoutCam6 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam6_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam6_32.ax" (
    echo Unregistering SpoutCam6 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam6_32.ax"
)

echo SpoutCam6 unregistration complete!
pause
