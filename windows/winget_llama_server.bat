@echo off
cd /d "%~dp0"
echo =====================================================
echo  Install llama.cpp via winget (Microsoft CDN - fast in CN)
echo =====================================================
where winget >nul 2>&1
if errorlevel 1 (
  echo winget not found.
  echo Windows 10: open Microsoft Store, search "App Installer", install it, then run this again.
  echo Or run: 0_deploy.bat  (mirror download route)
  pause
  exit /b 1
)
echo Running: winget install --id ggml.llamacpp -e ...
winget install --id ggml.llamacpp -e --accept-source-agreements --accept-package-agreements

echo.
echo Looking for llama-server.exe ...
where llama-server 2>nul

for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\ggml.llamacpp*") do (
  if exist "%%D\llama-server.exe" (
    echo Copying from %%D
    xcopy /E /I /Y "%%D\*.*" "%~dp0" >nul
  )
)
if exist llama-server.exe (
  echo OK - llama-server.exe is now in this folder.
) else (
  echo If not found: open a NEW cmd window and type:  where llama-server
  echo then copy that folder's files here.
)
pause
