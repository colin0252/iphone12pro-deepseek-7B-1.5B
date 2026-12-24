@echo off
rem usage: call try_download.bat <outfile> <minbytes> <url1> [url2 ...]
rem env: SPEED_LIMIT (default 8000 bytes/sec), SPEED_TIME (default 30 sec)
setlocal EnableDelayedExpansion
if not defined SPEED_LIMIT set SPEED_LIMIT=8000
if not defined SPEED_TIME set SPEED_TIME=30
set "OUT=%~1"
set "MIN=%~2"
shift
shift
:next
if "%~1"=="" goto fail
echo.
echo   [try] %~1
curl.exe -L -C - --connect-timeout 15 --speed-limit %SPEED_LIMIT% --speed-time %SPEED_TIME% --retry 1 -o "%OUT%" "%~1"
if exist "%OUT%" (
  for %%A in ("%OUT%") do set "SZ=%%~zA"
  if !SZ! GEQ %MIN% (
    echo   [ok] %OUT%  ^(!SZ! bytes^)
    endlocal & exit /b 0
  )
)
echo   [fail] too slow or error - next mirror...
shift
goto next
:fail
echo   [x] all mirrors failed for %OUT%
endlocal & exit /b 1
