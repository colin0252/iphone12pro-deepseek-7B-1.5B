@echo off
cd /d "%~dp0"
if exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (
  echo model already exists - skip.
  pause
  exit /b 0
)
echo DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (~1.12 GB) - trying mirrors...
call try_download.bat DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf 1000000000 "https://hf-mirror.com/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true" "https://modelscope.cn/models/unsloth/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/master/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf" "https://huggingface.co/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true"
if errorlevel 1 (
  echo All mirrors failed. Try again later (partial file resumes).
  pause
  exit /b 1
)
dir DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf
pause
