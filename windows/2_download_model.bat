@echo off
cd /d "%~dp0"
if exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (
  echo model already exists - skip.
  pause
  exit /b 0
)
echo Downloading DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (1.12 GB) ...
curl.exe -L -C - -o DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf "https://hf-mirror.com/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true"
dir DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf
pause
