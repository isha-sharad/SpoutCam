@echo off
cd /d "%~dp0"

echo Building All 16 SpoutCam Instances...
echo ===================================

REM Create output directory
if not exist "binaries\MULTIPLE_SPOUTCAM" mkdir "binaries\MULTIPLE_SPOUTCAM"

REM Backup original files
copy "source\cam.h" "source\cam.h.orig" >nul 2>&1
copy "source\dll.cpp" "source\dll.cpp.orig" >nul 2>&1

REM Define camera number and CLSID last-byte pairs
REM SpoutCam1=0x33, SpoutCam2=0x34, ..., SpoutCam16=0x42
set "CAM_LIST=1:33 2:34 3:35 4:36 5:37 6:38 7:39 8:3a 9:3b 10:3c 11:3d 12:3e 13:3f 14:40 15:41 16:42"

set COUNT=0
for %%P in (%CAM_LIST%) do set /a COUNT+=1

set CURRENT=0
for %%P in (%CAM_LIST%) do (
    set /a CURRENT+=1
    for /f "tokens=1,2 delims=:" %%A in ("%%P") do (
        call :build_cam %%A %%B
    )
)

REM Restore original files
echo.
echo Restoring original source files...
copy "source\cam.h.orig" "source\cam.h" >nul
copy "source\dll.cpp.orig" "source\dll.cpp" >nul
del "source\cam.h.orig"
del "source\dll.cpp.orig"

echo.
echo ===================================
echo All 16 SpoutCam instances built successfully!
echo.
echo Output files:
dir "binaries\MULTIPLE_SPOUTCAM\*.ax" /b
echo.
echo Ready to register with: register_all_spoutcams.bat
goto :eof

:build_cam
set CAM_NUM=%1
set HEX_BYTE=%2

echo.
echo [%CAM_NUM%/16] Building SpoutCam%CAM_NUM%...
powershell -Command "(Get-Content 'source\cam.h.orig') -replace '#define SPOUTCAMNAME \"SpoutCam\"', '#define SPOUTCAMNAME \"SpoutCam%CAM_NUM%\"' | Set-Content 'source\cam.h'"
powershell -Command "(Get-Content 'source\dll.cpp.orig') -replace '0xe9, 0x33\);', '0xe9, 0x%HEX_BYTE%);' | Set-Content 'source\dll.cpp'"

"C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe" SpoutCamDX.sln -p:Configuration=Release -p:Platform=x64 -verbosity:minimal
if exist "x64\Release\SpoutCam.ax" copy "x64\Release\SpoutCam.ax" "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_64.ax" >nul

"C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe" SpoutCamDX.sln -p:Configuration=Release -p:Platform=x86 -verbosity:minimal
if exist "Win32\Release\SpoutCam.ax" copy "Win32\Release\SpoutCam.ax" "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_32.ax" >nul

echo SpoutCam%CAM_NUM% complete!
goto :eof
