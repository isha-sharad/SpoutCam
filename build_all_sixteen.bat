@echo off
cd /d "%~dp0"

REM Use PowerShell 7 (pwsh.exe). It has saner Unicode/regex/encoding behavior than
REM Windows PowerShell 5.1. Fall back to powershell.exe if pwsh isn't installed.
set "PWSH=C:\Program Files\PowerShell\7\pwsh.exe"
if not exist "%PWSH%" set "PWSH=powershell.exe"

REM Optional first arg: cam spec. Default = all 16.
REM   build_all_sixteen.bat                -> 1..16
REM   build_all_sixteen.bat 5-16           -> 5..16
REM   build_all_sixteen.bat 5,7,9          -> 5, 7, 9
REM   build_all_sixteen.bat 4-8,12,15-16   -> 4..8, 12, 15, 16
REM   build_all_sixteen.bat 5              -> 5 only
set "CAM_SPEC=%~1"
if "%CAM_SPEC%"=="" set "CAM_SPEC=1-16"

REM Direct invocation of pwsh + redirect to temp file avoids the FOR /F
REM "cmd /c" quoting bug that mangles paths with spaces (e.g. "Program Files").
set "_CAMLIST_TMP=%TEMP%\spoutcam_list_%RANDOM%.txt"
"%PWSH%" -NoProfile -File "%~dp0parse_cam_spec.ps1" "%CAM_SPEC%" > "%_CAMLIST_TMP%"
if errorlevel 1 (
    del "%_CAMLIST_TMP%" >nul 2>&1
    echo ERROR: invalid cam spec "%CAM_SPEC%"
    echo Valid examples: 1-16  ^|  5,7,9  ^|  4-8,12,15-16  ^|  5
    exit /b 1
)
set "CAM_LIST="
set /p CAM_LIST=<"%_CAMLIST_TMP%"
del "%_CAMLIST_TMP%" >nul 2>&1
if "%CAM_LIST%"=="" (
    echo ERROR: empty cam list from spec "%CAM_SPEC%"
    exit /b 1
)

echo Building SpoutCam instances: %CAM_SPEC%
echo ===================================

REM Create output directory
if not exist "binaries\MULTIPLE_SPOUTCAM" mkdir "binaries\MULTIPLE_SPOUTCAM"

REM Backup original files
copy "source\cam.h" "source\cam.h.orig" >nul 2>&1
copy "source\dll.cpp" "source\dll.cpp.orig" >nul 2>&1

set COUNT=0
for %%P in (%CAM_LIST%) do set /a COUNT+=1

set CURRENT=0
for %%P in (%CAM_LIST%) do (
    set /a CURRENT+=1
    for /f "tokens=1,2 delims=:" %%A in ("%%P") do (
        call :build_cam %%A %%B
        if errorlevel 1 goto :restore_and_fail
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
echo Verifying CLSIDs in built binaries...

REM Post-build sanity check: every .ax file must contain a distinct CLSID last byte.
REM The CLSID signature is the first 15 bytes of {8E14549A-DB61-4309-AFA1-3578E927E9XX}
REM stored little-endian. We scan each .ax and read the 16th byte.
"%PWSH%" -NoProfile -Command ^
  "$dir = 'binaries\MULTIPLE_SPOUTCAM';" ^
  "$sig = [byte[]]@(0x9A,0x54,0x14,0x8E,0x61,0xDB,0x09,0x43,0xAF,0xA1,0x35,0x78,0xE9,0x27,0xE9);" ^
  "$bad = $false;" ^
  "$seen = @{};" ^
  "foreach ($f in Get-ChildItem \"$dir\SpoutCam*_64.ax\" | Sort-Object {[int]([regex]::Match($_.Name,'\d+').Value)}) {" ^
  "  $b = [System.IO.File]::ReadAllBytes($f.FullName);" ^
  "  $hits = @();" ^
  "  for ($i=0; $i -lt $b.Length-16; $i++) {" ^
  "    $m=$true;" ^
  "    for ($j=0;$j -lt 15; $j++){ if ($b[$i+$j] -ne $sig[$j]) {$m=$false; break} }" ^
  "    if ($m) { $hits += ('0x{0:X2}' -f $b[$i+15]) }" ^
  "  }" ^
  "  $byte = ($hits | Select-Object -First 1);" ^
  "  if (-not $byte) { Write-Host (\"  [FAIL] {0}: no CLSID found\" -f $f.Name); $bad=$true; continue }" ^
  "  if ($seen.ContainsKey($byte)) { Write-Host (\"  [FAIL] {0} shares CLSID {1} with {2}\" -f $f.Name,$byte,$seen[$byte]); $bad=$true } else { $seen[$byte] = $f.Name }" ^
  "  Write-Host (\"  {0,-22} -> CLSID ...{1}\" -f $f.Name, $byte)" ^
  "}" ^
  "if ($bad) { Write-Host ''; Write-Host '*** CLSID verification FAILED — binaries are not unique. ***' -ForegroundColor Red; exit 1 }" ^
  "Write-Host '';" ^
  "Write-Host 'All 16 binaries have distinct CLSIDs.' -ForegroundColor Green"

if errorlevel 1 (
  echo.
  echo Build produced binaries but CLSIDs collide. Check output above.
  exit /b 1
)

echo.
echo ===================================
echo All 16 SpoutCam instances built successfully!
echo.
echo Output files:
dir "binaries\MULTIPLE_SPOUTCAM\*.ax" /b
echo.
echo Ready to register with: register_all_spoutcams.bat
goto :eof

:restore_and_fail
echo.
echo Build failed. Restoring original source files...
if exist "source\cam.h.orig"   copy "source\cam.h.orig"   "source\cam.h"   >nul
if exist "source\dll.cpp.orig" copy "source\dll.cpp.orig" "source\dll.cpp" >nul
if exist "source\cam.h.orig"   del "source\cam.h.orig"
if exist "source\dll.cpp.orig" del "source\dll.cpp.orig"
exit /b 1

:purge_if_unregistered
REM %1 = file path (relative to script dir), %2 = expected CLSID registry key
if not exist "%~1" goto :eof
reg query "%~2" >nul 2>&1
if not errorlevel 1 goto :eof
echo   purging unregistered stale .ax: %~1
del /f /q "%~1" 2>nul
goto :eof

:build_cam
set CAM_NUM=%1
set HEX_BYTE=%2

echo.
echo [%CURRENT%/%COUNT%] Building SpoutCam%CAM_NUM%...

REM If the destination .ax exists but the cam is NOT currently registered,
REM pre-delete it to dodge file-lock conflicts with apps (Electron, browsers)
REM that have the .ax memory-mapped from a previous registration. Modern
REM Windows DLL loaders open .ax files with FILE_SHARE_DELETE, so deletion
REM succeeds even while the file is mapped — the new file we write afterward
REM is a fresh inode; the holding process keeps its old mapping until it
REM exits. We only do this when the CLSID is absent from the registry, so
REM we never orphan a regsvr32 entry pointing at a missing file.
call :purge_if_unregistered "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_64.ax" "HKLM\SOFTWARE\Classes\CLSID\{8E14549A-DB61-4309-AFA1-3578E927E9%HEX_BYTE%}"
call :purge_if_unregistered "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_32.ax" "HKLM\SOFTWARE\WOW6432Node\Classes\CLSID\{8E14549A-DB61-4309-AFA1-3578E927E9%HEX_BYTE%}"

REM Patch cam.h: replace any "SpoutCam" or "SpoutCamN" form with the target name.
REM Patch dll.cpp: replace the CLSID_SpoutCam last byte regardless of its current value.
REM We anchor on the preceding two bytes (0x27, 0xe9) so the property-page GUID is untouched.
"%PWSH%" -NoProfile -Command ^
  "$pat = '#define\s+SPOUTCAMNAME\s+\"SpoutCam\d*\"';" ^
  "$txt = Get-Content -Raw 'source\cam.h.orig';" ^
  "if (-not [regex]::IsMatch($txt, $pat)) { Write-Error 'cam.h pattern not found — source not in expected shape'; exit 1 }" ^
  "$new = [regex]::Replace($txt, $pat, '#define SPOUTCAMNAME \"SpoutCam%CAM_NUM%\"');" ^
  "Set-Content -NoNewline -Encoding ASCII 'source\cam.h' $new"
if errorlevel 1 exit /b 1

"%PWSH%" -NoProfile -Command ^
  "$pat = '0x27,\s*0xe9,\s*0x[0-9a-fA-F]{2}\);';" ^
  "$txt = Get-Content -Raw 'source\dll.cpp.orig';" ^
  "if (-not [regex]::IsMatch($txt, $pat)) { Write-Error 'dll.cpp CLSID pattern not found — source not in expected shape'; exit 1 }" ^
  "$new = [regex]::Replace($txt, $pat, '0x27, 0xe9, 0x%HEX_BYTE%);');" ^
  "Set-Content -NoNewline -Encoding ASCII 'source\dll.cpp' $new"
if errorlevel 1 exit /b 1

"C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe" SpoutCamDX.sln -p:Configuration=Release -p:Platform=x64 -verbosity:minimal
if errorlevel 1 exit /b 1
if not exist "x64\Release\SpoutCam.ax" ( echo ERROR: x64\Release\SpoutCam.ax was not produced. & exit /b 1 )
echo   -^> binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_64.ax
copy /y "x64\Release\SpoutCam.ax" "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_64.ax"
if errorlevel 1 (
  echo.
  echo ERROR: Could not overwrite binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_64.ax
  echo The destination file is locked. Likely causes:
  echo   - SpoutCam%CAM_NUM% is registered and currently loaded by an app ^(OBS, Zoom, Teams, browser tab, Camera app^).
  echo   - The Windows Frame Server service has it mapped ^(net stop FrameServer^).
  echo   - Antivirus is scanning the file.
  echo Close camera-using apps, run "regsvr32 /u" on this .ax, then re-run the build.
  exit /b 1
)

"C:\Program Files\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\MSBuild.exe" SpoutCamDX.sln -p:Configuration=Release -p:Platform=x86 -verbosity:minimal
if errorlevel 1 exit /b 1
if not exist "Win32\Release\SpoutCam.ax" ( echo ERROR: Win32\Release\SpoutCam.ax was not produced. & exit /b 1 )
echo   -^> binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_32.ax
copy /y "Win32\Release\SpoutCam.ax" "binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_32.ax"
if errorlevel 1 (
  echo.
  echo ERROR: Could not overwrite binaries\MULTIPLE_SPOUTCAM\SpoutCam%CAM_NUM%_32.ax
  echo The destination file is locked. Close camera apps and unregister this .ax, then re-run.
  exit /b 1
)

echo SpoutCam%CAM_NUM% complete!
goto :eof
