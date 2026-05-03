@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam7...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam7_64.ax" (
    echo Unregistering SpoutCam7 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam7_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam7_32.ax" (
    echo Unregistering SpoutCam7 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam7_32.ax"
)

echo SpoutCam7 unregistration complete!
pause
