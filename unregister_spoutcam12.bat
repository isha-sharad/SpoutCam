@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam12...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam12_64.ax" (
    echo Unregistering SpoutCam12 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam12_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam12_32.ax" (
    echo Unregistering SpoutCam12 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam12_32.ax"
)

echo SpoutCam12 unregistration complete!
pause
