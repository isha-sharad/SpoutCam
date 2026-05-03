@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam8...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam8_64.ax" (
    echo Unregistering SpoutCam8 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam8_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam8_32.ax" (
    echo Unregistering SpoutCam8 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam8_32.ax"
)

echo SpoutCam8 unregistration complete!
pause
