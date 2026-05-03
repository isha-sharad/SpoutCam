@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam16...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam16_64.ax" (
    echo Unregistering SpoutCam16 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam16_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam16_32.ax" (
    echo Unregistering SpoutCam16 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam16_32.ax"
)

echo SpoutCam16 unregistration complete!
pause
