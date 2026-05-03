@echo off
echo Unregister All SpoutCam Instances
echo =================================
echo.
echo This script will unregister all 16 SpoutCam instances.
echo If unregistration fails, try running as Administrator.
echo.
echo Press any key to continue or Ctrl+C to cancel...
pause >nul

cd /d "%~dp0"

echo.
echo Unregistering SpoutCam instances...
echo.

REM Unregister 64-bit versions
for /L %%i in (1,1,16) do (
    if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_64.ax" (
        echo Unregistering SpoutCam%%i (64-bit)...
        regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_64.ax"
        echo   SpoutCam%%i_64.ax unregistered
    )
)

echo.
echo Unregistering 32-bit versions (if available)...

REM Unregister 32-bit versions
for /L %%i in (1,1,16) do (
    if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_32.ax" (
        echo Unregistering SpoutCam%%i (32-bit)...
        regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_32.ax"
        echo   SpoutCam%%i_32.ax unregistered
    )
)

echo.
echo Unregistration complete!
echo.
echo All SpoutCam instances have been removed from the system.
echo.
pause
