@echo off
title SpoutCam Manager
color 0F
cd /d "%~dp0"

REM Check for admin privileges
net session >nul 2>&1
if errorlevel 1 (
    echo.
    echo ========================================
    echo           ADMIN REQUIRED
    echo ========================================
    echo.
    echo This script requires Administrator privileges
    echo to register/unregister DirectShow filters.
    echo.
    echo Please:
    echo 1. Right-click on spoutcam_manager.bat
    echo 2. Select "Run as administrator"
    echo.
    echo Press any key to exit...
    pause >nul
    exit /b 1
)

REM Define CLSID last-byte values for each camera (for status checks)
set "CLSID_1=E933"
set "CLSID_2=E934"
set "CLSID_3=E935"
set "CLSID_4=E936"
set "CLSID_5=E937"
set "CLSID_6=E938"
set "CLSID_7=E939"
set "CLSID_8=E93A"
set "CLSID_9=E93B"
set "CLSID_10=E93C"
set "CLSID_11=E93D"
set "CLSID_12=E93E"
set "CLSID_13=E93F"
set "CLSID_14=E940"
set "CLSID_15=E941"
set "CLSID_16=E942"

:main_menu
cls
echo.
echo ========================================
echo           SPOUTCAM MANAGER
echo ========================================
echo.
echo Choose which SpoutCam to manage:
echo.
echo  [1]  SpoutCam1       [9]  SpoutCam9
echo  [2]  SpoutCam2       [10] SpoutCam10
echo  [3]  SpoutCam3       [11] SpoutCam11
echo  [4]  SpoutCam4       [12] SpoutCam12
echo  [5]  SpoutCam5       [13] SpoutCam13
echo  [6]  SpoutCam6       [14] SpoutCam14
echo  [7]  SpoutCam7       [15] SpoutCam15
echo  [8]  SpoutCam8       [16] SpoutCam16
echo.
echo [A] Register ALL cameras
echo [U] Unregister ALL cameras
echo [B] Build all 16 cameras
echo [S] Status of ALL cameras
echo.
echo [Q] Quit
echo.
set /p choice="Enter your choice: "

if "%choice%"=="1" ( call :manage_cam 1 & goto main_menu )
if "%choice%"=="2" ( call :manage_cam 2 & goto main_menu )
if "%choice%"=="3" ( call :manage_cam 3 & goto main_menu )
if "%choice%"=="4" ( call :manage_cam 4 & goto main_menu )
if "%choice%"=="5" ( call :manage_cam 5 & goto main_menu )
if "%choice%"=="6" ( call :manage_cam 6 & goto main_menu )
if "%choice%"=="7" ( call :manage_cam 7 & goto main_menu )
if "%choice%"=="8" ( call :manage_cam 8 & goto main_menu )
if "%choice%"=="9" ( call :manage_cam 9 & goto main_menu )
if "%choice%"=="10" ( call :manage_cam 10 & goto main_menu )
if "%choice%"=="11" ( call :manage_cam 11 & goto main_menu )
if "%choice%"=="12" ( call :manage_cam 12 & goto main_menu )
if "%choice%"=="13" ( call :manage_cam 13 & goto main_menu )
if "%choice%"=="14" ( call :manage_cam 14 & goto main_menu )
if "%choice%"=="15" ( call :manage_cam 15 & goto main_menu )
if "%choice%"=="16" ( call :manage_cam 16 & goto main_menu )
if /i "%choice%"=="A" goto register_all
if /i "%choice%"=="U" goto unregister_all
if /i "%choice%"=="B" goto build_all
if /i "%choice%"=="S" goto status_all
if /i "%choice%"=="Q" exit /b
echo Invalid choice. Press any key to try again...
pause >nul
goto main_menu

:manage_cam
set CAM_NUM=%1
call set "CAM_CLSID=%%CLSID_%CAM_NUM%%%"

:manage_cam_menu
cls
echo.
echo ========================================
echo       SPOUTCAM%CAM_NUM% MANAGEMENT
echo ========================================
echo.
echo [R] Register SpoutCam%CAM_NUM%
echo [U] Unregister SpoutCam%CAM_NUM%
echo [P] Properties/Settings
echo [S] Status (check if registered)
echo.
echo [M] Back to Main Menu
echo.
set /p subchoice="Enter your choice: "

if /i "%subchoice%"=="R" (
    echo.
    echo Registering SpoutCam%CAM_NUM%...
    if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_64.ax" (
        regsvr32.exe "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_64.ax"
    ) else (
        echo ERROR: SpoutCam%CAM_NUM%_64.ax not found. Build first.
    )
    echo.
    echo Press any key to continue...
    pause >nul
    goto manage_cam_menu
)
if /i "%subchoice%"=="U" (
    echo.
    echo Unregistering SpoutCam%CAM_NUM%...
    if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_64.ax" (
        regsvr32.exe /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_64.ax"
    ) else (
        echo ERROR: SpoutCam%CAM_NUM%_64.ax not found.
    )
    echo.
    echo Press any key to continue...
    pause >nul
    goto manage_cam_menu
)
if /i "%subchoice%"=="P" (
    echo.
    echo Opening SpoutCam%CAM_NUM% Properties...
    if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%Properties.cmd" (
        cd "binaries\MULTIPLE_SPOUTCAM"
        call SpoutCam%CAM_NUM%Properties.cmd
        cd ..\..
    ) else (
        echo Properties script not found for SpoutCam%CAM_NUM%.
    )
    echo.
    echo Press any key to continue...
    pause >nul
    goto manage_cam_menu
)
if /i "%subchoice%"=="S" (
    echo.
    echo Checking SpoutCam%CAM_NUM% status...
    if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_64.ax" (
        echo   File: SpoutCam%CAM_NUM%_64.ax exists
        reg query "HKCR\CLSID\{8E14549A-DB61-4309-AFA1-3578E927%CAM_CLSID%}" >nul 2>&1
        if errorlevel 1 (
            echo   Registry: SpoutCam%CAM_NUM% NOT registered
        ) else (
            echo   Registry: SpoutCam%CAM_NUM% registered
        )
    ) else (
        echo   File: SpoutCam%CAM_NUM%_64.ax NOT found
    )
    echo.
    echo Press any key to continue...
    pause >nul
    goto manage_cam_menu
)
if /i "%subchoice%"=="M" goto :eof
echo Invalid choice. Press any key to try again...
pause >nul
goto manage_cam_menu

:status_all
cls
echo.
echo ========================================
echo        STATUS OF ALL CAMERAS
echo ========================================
echo.
for /L %%i in (1,1,16) do (
    call :check_status %%i
)
echo.
echo Press any key to return to main menu...
pause >nul
goto main_menu

:check_status
set CS_NUM=%1
call set "CS_CLSID=%%CLSID_%CS_NUM%%%"
if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CS_NUM%_64.ax" (
    reg query "HKCR\CLSID\{8E14549A-DB61-4309-AFA1-3578E927%CS_CLSID%}" >nul 2>&1
    if errorlevel 1 (
        echo   SpoutCam%CS_NUM%: Built [not registered]
    ) else (
        echo   SpoutCam%CS_NUM%: Built [registered]
    )
) else (
    echo   SpoutCam%CS_NUM%: Not built
)
goto :eof

:register_all
cls
echo.
echo ========================================
echo        REGISTER ALL CAMERAS
echo ========================================
echo.
echo This will register all 16 SpoutCam instances.
echo.
set /p confirm="Continue? (Y/N): "
if /i not "%confirm%"=="Y" goto main_menu

echo.
echo Registering all SpoutCam instances...
for /L %%i in (1,1,16) do (
    if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_64.ax" (
        echo   Registering SpoutCam%%i...
        regsvr32.exe /s "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_64.ax"
    )
)
echo.
echo Registration complete!
echo.
echo Press any key to return to main menu...
pause >nul
goto main_menu

:unregister_all
cls
echo.
echo ========================================
echo       UNREGISTER ALL CAMERAS
echo ========================================
echo.
echo This will unregister all 16 SpoutCam instances.
echo.
set /p confirm="Continue? (Y/N): "
if /i not "%confirm%"=="Y" goto main_menu

echo.
echo Unregistering all SpoutCam instances...
for /L %%i in (1,1,16) do (
    if exist "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_64.ax" (
        echo   Unregistering SpoutCam%%i...
        regsvr32.exe /s /u "binaries\MULTIPLE_SPOUTCAM\SpoutCam%%i_64.ax"
    )
)
echo.
echo Unregistration complete!
echo.
echo Press any key to return to main menu...
pause >nul
goto main_menu

:build_all
cls
echo.
echo ========================================
echo         BUILD ALL CAMERAS
echo ========================================
echo.
echo This will build all 16 SpoutCam instances.
echo This may take several minutes...
echo.
set /p confirm="Continue? (Y/N): "
if /i not "%confirm%"=="Y" goto main_menu

echo.
echo Building all SpoutCam instances...
call build_all_sixteen.bat
echo.
echo Press any key to return to main menu...
pause >nul
goto main_menu
