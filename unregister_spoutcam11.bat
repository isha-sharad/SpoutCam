@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam11...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam11_64.ax" (
    echo Unregistering SpoutCam11 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam11_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam11_32.ax" (
    echo Unregistering SpoutCam11 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam11_32.ax"
)

echo SpoutCam11 unregistration complete!
pause
