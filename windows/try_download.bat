@echo off
rem usage: call try_download.bat <outfile> <minbytes> <url1> [url2 ...]
setlocal EnableDelayedExpansion
set "OUT=%~1"
set "MIN=%~2"
shift
shift
:next
if "%~1"=="" goto fail
echo.
echo   [try] %~1
curl.exe -L -C - --connect-timeout 15 --speed-limit 30000 --speed-time 20 -o "%OUT%" "%~1"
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
