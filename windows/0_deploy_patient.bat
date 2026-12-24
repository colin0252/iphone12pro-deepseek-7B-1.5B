@echo off
cd /d "%~dp0"
echo =====================================================
echo  PATIENT deploy: no speed limit, resume with curl -C -
echo  (use when mirrors are only 4-6 KB/s)
echo =====================================================
if exist llama-server.exe goto model

echo [1/2] llama-server zip (26 MB) - patient mode ...
curl.exe -L -C - --retry 3 --retry-delay 5 -o llama-b13368-bin-win-cpu-x64.zip "https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip"
if not exist llama-b13368-bin-win-cpu-x64.zip (
  curl.exe -L -C - --retry 3 --retry-delay 5 -o llama-b13368-bin-win-cpu-x64.zip "https://ghfast.top/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip"
)
if exist llama-b13368-bin-win-cpu-x64.zip tar -xf llama-b13368-bin-win-cpu-x64.zip

:model
if exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf goto done
echo [2/2] model 1.12 GB - patient mode ...
curl.exe -L -C - --retry 3 --retry-delay 5 -o DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf "https://hf-mirror.com/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true"

:done
echo.
dir /b llama-server.exe
dir /b DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf
echo.
echo If something is missing: just run this bat again - curl resumes from where it stopped.
pause
