@echo off
echo Register All SpoutCam Instances
echo ===============================
echo.
echo This script will register all 16 SpoutCam instances.
echo If registration fails, try running as Administrator.
echo.
echo Press any key to continue or Ctrl+C to cancel...
pause >nul

cd /d "%~dp0"

echo.
echo Registering SpoutCam instances...
echo.

REM Register 64-bit versions
for /L %%i in (1,1,16) do (
    if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_64.ax" (
        echo Registering SpoutCam%%i (64-bit)...
        regsvr32.exe "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_64.ax"
        if errorlevel 1 (
            echo   ERROR: Failed to register SpoutCam%%i_64.ax
        ) else (
            echo   SpoutCam%%i_64.ax registered successfully
        )
    )
)

echo.
echo Registering 32-bit versions (if available)...

REM Register 32-bit versions
for /L %%i in (1,1,16) do (
    if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_32.ax" (
        echo Registering SpoutCam%%i (32-bit)...
        regsvr32.exe "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_32.ax"
        if errorlevel 1 (
            echo   ERROR: Failed to register SpoutCam%%i_32.ax
        ) else (
            echo   SpoutCam%%i_32.ax registered successfully
        )
    )
)

echo.
echo Registration complete!
echo.
echo You should now see SpoutCam1 through SpoutCam16
echo in your video source list in applications like OBS, etc.
echo.
echo Use SpoutCamSettings.exe to configure each camera's settings.
echo.
pause
