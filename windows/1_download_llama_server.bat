@echo off
cd /d "%~dp0"
if exist llama-server.exe (
  echo llama-server.exe already exists - skip.
  pause
  exit /b 0
)
echo llama.cpp Windows CPU build b13368 (~26 MB) - trying mirrors...
call try_download.bat llama-b13368-bin-win-cpu-x64.zip 20000000 "https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" "https://ghfast.top/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" "https://ghproxy.net/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" "https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip"
if errorlevel 1 (
  echo All mirrors failed. Download by hand: https://github.com/ggml-org/llama.cpp/releases/tag/b13368
  pause
  exit /b 1
)
tar -xf llama-b13368-bin-win-cpu-x64.zip
dir /b *.exe
pause
