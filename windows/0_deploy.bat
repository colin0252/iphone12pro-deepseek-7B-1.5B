@echo off
setlocal
cd /d "%~dp0"
echo =====================================================
echo  Windows deploy: llama-server + DeepSeek-R1-1.5B
echo =====================================================

if not exist llama-server.exe (
  echo [1/2] Downloading llama.cpp Windows CPU build b13368 ...
  curl.exe -L -o llama-b13368-bin-win-cpu-x64.zip "https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip"
  if not exist llama-b13368-bin-win-cpu-x64.zip (
    echo Download failed. Download it manually from:
    echo   https://github.com/ggml-org/llama.cpp/releases/tag/b13368
    echo   file: llama-b13368-bin-win-cpu-x64.zip
    pause
    exit /b 1
  )
  tar -xf llama-b13368-bin-win-cpu-x64.zip
) else (
  echo [1/2] llama-server.exe already exists - skip.
)

if not exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (
  echo [2/2] Downloading model 1.12GB from hf-mirror ...
  curl.exe -L -C - -o DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf "https://hf-mirror.com/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true"
) else (
  echo [2/2] model already exists - skip.
)

echo.
echo Check:
dir /b llama-server.exe
dir /b DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf
echo.
echo Next steps:
echo   1) right-click 4_firewall_allow_8080.bat - Run as administrator
echo   2) double-click 3_start_llama_server.bat
echo   3) double-click check_ip.bat  (use http://YOUR-IP:8080 in the phone app)
pause
