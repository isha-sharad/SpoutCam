@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam9...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam9_64.ax" (
    echo Unregistering SpoutCam9 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam9_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam9_32.ax" (
    echo Unregistering SpoutCam9 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam9_32.ax"
)

echo SpoutCam9 unregistration complete!
pause
