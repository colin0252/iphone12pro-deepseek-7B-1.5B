@echo off
setlocal EnableDelayedExpansion
cd /d "%~dp0"
echo =====================================================
echo  Clash proxy deploy: llama-server + DeepSeek-R1-1.5B
echo  (uses your Clash node - direct github + huggingface)
echo =====================================================

set "PORT=%~1"
if defined PORT goto haveset

echo Scanning local proxy ports ...
for %%P in (7890 7897 7891 7892 10809 10808 1080 2080 8080) do (
  if not defined PORT (
    curl.exe -s -m 3 -x http://127.0.0.1:%%P -o nul https://www.gstatic.com/generate_204 && set "PORT=%%P"
  )
)
if not defined PORT (
  echo.
  echo No local proxy port detected.
  echo   1) Make sure Clash is running with a node selected.
  echo   2) Check the "Mixed Port" in Clash settings:
  echo        Clash Verge / Verge Rev: default 7897
  echo        Clash for Windows:       7890
  echo   3) Run this file with the port number, e.g.:  0_deploy_clash.bat 7890
  pause
  exit /b 1
)

:haveset
echo Using proxy: http://127.0.0.1:%PORT%
set "HTTP_PROXY=http://127.0.0.1:%PORT%"
set "HTTPS_PROXY=http://127.0.0.1:%PORT%"
set "ALL_PROXY=http://127.0.0.1:%PORT%"
curl.exe -s -m 8 -x http://127.0.0.1:%PORT% -o nul https://www.gstatic.com/generate_204
if errorlevel 1 (
  echo [warn] proxy test failed - the node may be down. Continuing anyway.
)

if exist llama-server.exe goto model
echo.
echo [1/2] llama.cpp Windows CPU build b13368 (26 MB) via proxy ...
curl.exe -L -C - --retry 3 --retry-delay 3 -o llama-b13368-bin-win-cpu-x64.zip "https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip"
if not exist llama-b13368-bin-win-cpu-x64.zip (
  echo Download failed - check your Clash node and try again.
  pause
  exit /b 1
)
tar -xf llama-b13368-bin-win-cpu-x64.zip

:model
if exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf goto done
echo.
echo [2/2] model 1.12 GB via proxy ...
curl.exe -L -C - --retry 3 --retry-delay 3 -o DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf "https://huggingface.co/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true"
if not exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (
  echo Download failed - check your Clash node and try again.
  pause
  exit /b 1
)

:done
echo.
echo Check:
dir /b llama-server.exe
dir /b DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf
echo.
echo Next: 4_firewall_allow_8080.bat (Run as administrator)
echo       3_start_llama_server.bat
echo       check_ip.bat
pause
