@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"

REM ============================================================================
REM Register all 16 SpoutCam DirectShow filters.
REM
REM Default: 64-bit only (sufficient for OBS 28+, Chrome/Edge/Firefox, Zoom,
REM          Teams, Discord, Slack, Claude desktop, vMix x64, TouchDesigner x64,
REM          and every other 64-bit camera-using app on a modern Windows box).
REM
REM Pass --with-32bit (or -32) to also register the 32-bit .ax files. You only
REM need this if you have a 32-bit app that wants to use SpoutCam (e.g. Skype
REM Classic, very old OBS, certain Adobe sub-processes).
REM
REM Self-elevates to Administrator. Uses /s so regsvr32 doesn't pop dialogs.
REM Calls the matching-bitness regsvr32 explicitly. Verifies the registry
REM after registration completes.
REM ============================================================================

REM ---- Self-elevate ----
net session >nul 2>&1
if errorlevel 1 (
    echo Not running as Administrator. Re-launching elevated...
    if "%~1"=="" (
        powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs -Wait"
    ) else (
        powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList '%*' -Verb RunAs -Wait"
    )
    exit /b
)

REM ---- Parse args ----
set "WITH_32BIT=0"
:parse_args
if /i "%~1"=="--with-32bit" ( set "WITH_32BIT=1" & shift & goto :parse_args )
if /i "%~1"=="-32"          ( set "WITH_32BIT=1" & shift & goto :parse_args )
if not "%~1"=="" ( shift & goto :parse_args )

set "REGSVR_64=%SystemRoot%\System32\regsvr32.exe"
set "REGSVR_32=%SystemRoot%\SysWOW64\regsvr32.exe"

REM Auto-detect AX_DIR: dev layout (binaries\MULTIPLE_SPOUTCAM\) or
REM release-zip layout (binaries\). Use SpoutCam1_64.ax as the probe.
set "AX_DIR="
if exist "%~dp0binaries\MULTIPLE_SPOUTCAM\SpoutCam1_64.ax" set "AX_DIR=%~dp0binaries\MULTIPLE_SPOUTCAM"
if "%AX_DIR%"=="" if exist "%~dp0binaries\SpoutCam1_64.ax" set "AX_DIR=%~dp0binaries"
if "%AX_DIR%"=="" (
    echo ERROR: cannot locate SpoutCam .ax binaries.
    echo Looked in:
    echo   %~dp0binaries\MULTIPLE_SPOUTCAM\
    echo   %~dp0binaries\
    pause
    exit /b 1
)

echo Register All SpoutCam Instances
echo ===============================
echo Source folder : %AX_DIR%
echo 64-bit regsvr : %REGSVR_64%
if "%WITH_32BIT%"=="1" echo 32-bit regsvr : %REGSVR_32%
if "%WITH_32BIT%"=="0" echo 32-bit         : SKIPPED ^(pass --with-32bit to include^)
echo.

set /a OK64=0, FAIL64=0, MISS64=0
set /a OK32=0, FAIL32=0, MISS32=0

echo --- 64-bit ---
for /L %%i in (1,1,16) do (
    set "AX=!AX_DIR!\SpoutCam%%i_64.ax"
    if exist "!AX!" (
        "!REGSVR_64!" /s "!AX!"
        if !errorlevel! EQU 0 (
            echo   [OK]   SpoutCam%%i_64.ax
            set /a OK64+=1
        ) else (
            echo   [FAIL] SpoutCam%%i_64.ax  ^(regsvr32 exit !errorlevel!^)
            set /a FAIL64+=1
        )
    ) else (
        echo   [SKIP] SpoutCam%%i_64.ax not found
        set /a MISS64+=1
    )
)

if "%WITH_32BIT%"=="1" (
    echo.
    echo --- 32-bit ---
    for /L %%i in (1,1,16) do (
        set "AX=!AX_DIR!\SpoutCam%%i_32.ax"
        if exist "!AX!" (
            "!REGSVR_32!" /s "!AX!"
            if !errorlevel! EQU 0 (
                echo   [OK]   SpoutCam%%i_32.ax
                set /a OK32+=1
            ) else (
                echo   [FAIL] SpoutCam%%i_32.ax  ^(regsvr32 exit !errorlevel!^)
                set /a FAIL32+=1
            )
        ) else (
            echo   [SKIP] SpoutCam%%i_32.ax not found
            set /a MISS32+=1
        )
    )
)

echo.
echo === Summary ===
echo  64-bit: !OK64! ok, !FAIL64! failed, !MISS64! missing
if "%WITH_32BIT%"=="1" echo  32-bit: !OK32! ok, !FAIL32! failed, !MISS32! missing

REM ---- Registry verification ----
echo.
echo === Registry verification ^(HKLM\SOFTWARE\Classes\CLSID^) ===
set "PWSH=C:\Program Files\PowerShell\7\pwsh.exe"
if not exist "%PWSH%" set "PWSH=powershell.exe"

"%PWSH%" -NoProfile -Command ^
  "$with32 = '%WITH_32BIT%' -eq '1';" ^
  "$found64 = @(); $found32 = @();" ^
  "foreach ($xx in 0x33..0x42) {" ^
  "  $g = ('{{8E14549A-DB61-4309-AFA1-3578E927E9{0:X2}}}' -f $xx);" ^
  "  $cam = 'SpoutCam{0}' -f ($xx - 0x32);" ^
  "  $p64 = Join-Path 'HKLM:\SOFTWARE\Classes\CLSID' $g;" ^
  "  if (Test-Path $p64) {" ^
  "    $ip = Join-Path $p64 'InprocServer32';" ^
  "    $v = if (Test-Path $ip) { (Get-ItemProperty $ip -Name '(default)' -ErrorAction SilentlyContinue).'(default)' } else { '(no InprocServer32)' };" ^
  "    $found64 += [pscustomobject]@{ Cam = $cam; CLSID = $g; Path = $v }" ^
  "  }" ^
  "  $p32 = Join-Path 'HKLM:\SOFTWARE\WOW6432Node\Classes\CLSID' $g;" ^
  "  if (Test-Path $p32) {" ^
  "    $ip = Join-Path $p32 'InprocServer32';" ^
  "    $v = if (Test-Path $ip) { (Get-ItemProperty $ip -Name '(default)' -ErrorAction SilentlyContinue).'(default)' } else { '(no InprocServer32)' };" ^
  "    $found32 += [pscustomobject]@{ Cam = $cam; CLSID = $g; Path = $v }" ^
  "  }" ^
  "}" ^
  "Write-Host '64-bit registry entries:';" ^
  "if ($found64.Count -eq 0) { Write-Host '  (none)' -ForegroundColor Yellow }" ^
  "else { $found64 | ForEach-Object { Write-Host ('  {0,-11} {1}  ->  {2}' -f $_.Cam, $_.CLSID, $_.Path) } }" ^
  "if ($with32) {" ^
  "  Write-Host '';" ^
  "  Write-Host '32-bit registry entries (WOW6432Node):';" ^
  "  if ($found32.Count -eq 0) { Write-Host '  (none)' -ForegroundColor Yellow }" ^
  "  else { $found32 | ForEach-Object { Write-Host ('  {0,-11} {1}  ->  {2}' -f $_.Cam, $_.CLSID, $_.Path) } }" ^
  "}" ^
  "Write-Host '';" ^
  "$ok = ($found64.Count -eq 16) -and ((-not $with32) -or ($found32.Count -eq 16));" ^
  "if ($ok) { Write-Host 'OK: all expected CLSIDs are registered.' -ForegroundColor Green }" ^
  "else { Write-Host ('NOT FULLY REGISTERED: 64-bit found {0}/16{1}.' -f $found64.Count, $(if ($with32) { (', 32-bit found {0}/16' -f $found32.Count) } else { '' })) -ForegroundColor Yellow }"

echo.
echo SpoutCam1 through SpoutCam16 should now appear in 64-bit camera apps
echo (OBS, Zoom, Teams, browsers, etc.). Use SpoutCamSettings.exe to configure.
echo.
pause
endlocal
