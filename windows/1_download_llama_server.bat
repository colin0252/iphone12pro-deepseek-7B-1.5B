@echo off
cd /d "%~dp0"
if exist llama-server.exe (
  echo llama-server.exe already exists - skip.
  pause
  exit /b 0
)
echo Downloading llama.cpp Windows CPU build b13368 (~26 MB) ...
curl.exe -L -o llama-b13368-bin-win-cpu-x64.zip "https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip"
if not exist llama-b13368-bin-win-cpu-x64.zip (
  echo Download failed. Get it manually from
  echo   https://github.com/ggml-org/llama.cpp/releases/tag/b13368
  pause
  exit /b 1
)
tar -xf llama-b13368-bin-win-cpu-x64.zip
dir /b *.exe
pause
