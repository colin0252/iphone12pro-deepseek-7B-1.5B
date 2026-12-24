@echo off
cd /d "%~dp0"
echo =====================================================
echo  Windows deploy: llama-server + DeepSeek-R1-1.5B
echo  (mirrors: gh-proxy.com / ghfast.top / hf-mirror / modelscope)
echo =====================================================

if exist llama-server.exe goto model

echo.
echo [1/2] llama.cpp Windows CPU build b13368 (~26 MB)
call try_download.bat llama-b13368-bin-win-cpu-x64.zip 20000000 "https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" "https://ghfast.top/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" "https://ghproxy.net/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" "https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip"
if errorlevel 1 goto fail
tar -xf llama-b13368-bin-win-cpu-x64.zip

:model
if exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf goto done

echo.
echo [2/2] Model DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (~1.12 GB)
call try_download.bat DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf 1000000000 "https://hf-mirror.com/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true" "https://modelscope.cn/models/unsloth/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/master/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf" "https://huggingface.co/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true"
if errorlevel 1 goto fail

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
exit /b 0

:fail
echo.
echo Download failed. Run this again later: curl keeps the partial file and resumes (curl -C -).
pause
exit /b 1
