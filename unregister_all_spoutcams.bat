@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"

REM ============================================================================
REM Unregister all 16 SpoutCam DirectShow filters.
REM
REM Default: 64-bit only.
REM Pass --with-32bit (or -32) to also unregister the 32-bit .ax files.
REM Pass --all to scan and remove every SpoutCam CLSID found in the registry,
REM   even if the corresponding .ax file is missing or the bitness flag wasn't
REM   set. Useful for cleaning up after a previous install you no longer have
REM   the binaries for.
REM
REM Self-elevates. Uses regsvr32 /s. Verifies that nothing is left registered
REM after running.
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
set "MODE_ALL=0"
:parse_args
if /i "%~1"=="--with-32bit" ( set "WITH_32BIT=1" & shift & goto :parse_args )
if /i "%~1"=="-32"          ( set "WITH_32BIT=1" & shift & goto :parse_args )
if /i "%~1"=="--all"        ( set "MODE_ALL=1" & set "WITH_32BIT=1" & shift & goto :parse_args )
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
set "PWSH=C:\Program Files\PowerShell\7\pwsh.exe"
if not exist "%PWSH%" set "PWSH=powershell.exe"

REM CLSID last-byte lookup: SpoutCamN -> 0x32 + N (N = 1..16 -> 33..42 hex).
set "BYTE_1=33"  & set "BYTE_2=34"  & set "BYTE_3=35"  & set "BYTE_4=36"
set "BYTE_5=37"  & set "BYTE_6=38"  & set "BYTE_7=39"  & set "BYTE_8=3A"
set "BYTE_9=3B"  & set "BYTE_10=3C" & set "BYTE_11=3D" & set "BYTE_12=3E"
set "BYTE_13=3F" & set "BYTE_14=40" & set "BYTE_15=41" & set "BYTE_16=42"

echo Unregister All SpoutCam Instances
echo =================================
echo Source folder : %AX_DIR%
if "%MODE_ALL%"=="1" echo Mode          : --all ^(scrub registry by CLSID, no file required^)
if "%WITH_32BIT%"=="1" echo Bitness       : 64-bit AND 32-bit
if "%WITH_32BIT%"=="0" echo Bitness       : 64-bit only ^(pass --with-32bit to include 32-bit^)
echo.

REM Counters:
REM   OK     - was registered, regsvr32 /u succeeded
REM   FAIL   - was registered, regsvr32 /u failed
REM   NOTREG - CLSID not in registry, nothing to do
REM   NOFILE - CLSID in registry but .ax file missing (use --all to scrub)
set /a OK64=0, FAIL64=0, NOTREG64=0, NOFILE64=0
set /a OK32=0, FAIL32=0, NOTREG32=0, NOFILE32=0

if "%MODE_ALL%"=="1" goto :scrub_registry

echo --- 64-bit ---
for /L %%i in (1,1,16) do (
    set "AX=!AX_DIR!\SpoutCam%%i_64.ax"
    set "CLSID_KEY=HKLM\SOFTWARE\Classes\CLSID\{8E14549A-DB61-4309-AFA1-3578E927E9!BYTE_%%i!}"
    reg query "!CLSID_KEY!" >nul 2>&1
    if !errorlevel! NEQ 0 (
        echo   [NOT REGISTERED] SpoutCam%%i_64.ax
        set /a NOTREG64+=1
    ) else if exist "!AX!" (
        "!REGSVR_64!" /u /s "!AX!"
        if !errorlevel! EQU 0 (
            echo   [OK]   SpoutCam%%i_64.ax  ^(unregistered^)
            set /a OK64+=1
        ) else (
            echo   [FAIL] SpoutCam%%i_64.ax  ^(regsvr32 exit !errorlevel!^)
            set /a FAIL64+=1
        )
    ) else (
        echo   [NO FILE] SpoutCam%%i_64.ax registered but file missing - use --all to scrub
        set /a NOFILE64+=1
    )
)

if "%WITH_32BIT%"=="1" (
    echo.
    echo --- 32-bit ---
    for /L %%i in (1,1,16) do (
        set "AX=!AX_DIR!\SpoutCam%%i_32.ax"
        set "CLSID_KEY=HKLM\SOFTWARE\WOW6432Node\Classes\CLSID\{8E14549A-DB61-4309-AFA1-3578E927E9!BYTE_%%i!}"
        reg query "!CLSID_KEY!" >nul 2>&1
        if !errorlevel! NEQ 0 (
            echo   [NOT REGISTERED] SpoutCam%%i_32.ax
            set /a NOTREG32+=1
        ) else if exist "!AX!" (
            "!REGSVR_32!" /u /s "!AX!"
            if !errorlevel! EQU 0 (
                echo   [OK]   SpoutCam%%i_32.ax  ^(unregistered^)
                set /a OK32+=1
            ) else (
                echo   [FAIL] SpoutCam%%i_32.ax  ^(regsvr32 exit !errorlevel!^)
                set /a FAIL32+=1
            )
        ) else (
            echo   [NO FILE] SpoutCam%%i_32.ax registered but file missing - use --all to scrub
            set /a NOFILE32+=1
        )
    )
)

echo.
echo === Summary ===
echo  64-bit: !OK64! unregistered, !FAIL64! failed, !NOTREG64! not registered, !NOFILE64! no file
if "%WITH_32BIT%"=="1" echo  32-bit: !OK32! unregistered, !FAIL32! failed, !NOTREG32! not registered, !NOFILE32! no file
goto :verify

:scrub_registry
echo --- Scrubbing registry directly ^(--all mode^) ---
"%PWSH%" -NoProfile -Command ^
  "$removed = 0; $kept = 0;" ^
  "foreach ($xx in 0x33..0x42) {" ^
  "  $g = ('{{8E14549A-DB61-4309-AFA1-3578E927E9{0:X2}}}' -f $xx);" ^
  "  foreach ($root in 'HKLM:\SOFTWARE\Classes\CLSID','HKLM:\SOFTWARE\WOW6432Node\Classes\CLSID') {" ^
  "    $p = Join-Path $root $g;" ^
  "    if (Test-Path $p) {" ^
  "      try { Remove-Item -Path $p -Recurse -Force -ErrorAction Stop; Write-Host ('  [REMOVED] ' + $root + '\' + $g); $removed++ }" ^
  "      catch { Write-Host ('  [FAIL]    ' + $root + '\' + $g + ' : ' + $_.Exception.Message) -ForegroundColor Red; $kept++ }" ^
  "    }" ^
  "  }" ^
  "  foreach ($catRoot in 'HKLM:\SOFTWARE\Classes\CLSID','HKLM:\SOFTWARE\WOW6432Node\Classes\CLSID') {" ^
  "    $cat = Join-Path $catRoot '{860BB310-5D01-11D0-BD3B-00A0C911CE86}\Instance' | Join-Path -ChildPath $g;" ^
  "    if (Test-Path $cat) { try { Remove-Item -Path $cat -Recurse -Force; Write-Host ('  [REMOVED] ' + $cat) } catch {} }" ^
  "  }" ^
  "}" ^
  "Write-Host (\"Removed {0}, kept {1}\" -f $removed, $kept)"

:verify
REM ---- Registry verification ----
echo.
echo === Registry verification ^(should be empty^) ===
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
  "Write-Host '64-bit:';" ^
  "if ($found64.Count -eq 0) { Write-Host '  (clean)' -ForegroundColor Green }" ^
  "else { $found64 | ForEach-Object { Write-Host ('  STILL PRESENT: {0,-11} {1}  ->  {2}' -f $_.Cam, $_.CLSID, $_.Path) -ForegroundColor Yellow } }" ^
  "Write-Host '';" ^
  "Write-Host '32-bit (WOW6432Node):';" ^
  "if ($found32.Count -eq 0) { Write-Host '  (clean)' -ForegroundColor Green }" ^
  "else { $found32 | ForEach-Object { Write-Host ('  STILL PRESENT: {0,-11} {1}  ->  {2}' -f $_.Cam, $_.CLSID, $_.Path) -ForegroundColor Yellow } }" ^
  "Write-Host '';" ^
  "if (($found64.Count -eq 0) -and ($found32.Count -eq 0)) { Write-Host 'OK: no SpoutCam CLSIDs remain in the registry.' -ForegroundColor Green }" ^
  "else { Write-Host 'Some entries still present. Re-run with --all to scrub them by CLSID.' -ForegroundColor Yellow }"

echo.
echo Note: any process that already mapped a SpoutCam .ax keeps it loaded
echo until the process exits. Quit camera-using apps for a complete cleanup.
echo.
pause
endlocal
