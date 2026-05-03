@echo off
cd /d "%~dp0"

echo Unregistering SpoutCam10...
echo ==========================

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam10_64.ax" (
    echo Unregistering SpoutCam10 (64-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam10_64.ax"
)

if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam10_32.ax" (
    echo Unregistering SpoutCam10 (32-bit)...
    regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam10_32.ax"
)

echo SpoutCam10 unregistration complete!
pause
