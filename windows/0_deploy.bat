@echo off
cd /d "%~dp0"
echo =====================================================
echo  Windows deploy: llama-server + DeepSeek-R1-1.5B
echo =====================================================

if exist llama-server.exe goto model

echo [1/2] llama-server: trying winget (Microsoft CDN) first ...
where winget >nul 2>&1
if not errorlevel 1 (
  winget install --id ggml.llamacpp -e --accept-source-agreements --accept-package-agreements
  for /d %%D in ("%LOCALAPPDATA%\Microsoft\WinGet\Packages\ggml.llamacpp*") do (
    if exist "%%D\llama-server.exe" xcopy /E /I /Y "%%D\*.*" "%~dp0" >nul
  )
)
if exist llama-server.exe (
  echo   [ok] llama-server.exe from winget
  goto model
)

echo [1/2] winget failed or not found - trying mirrors (26 MB) ...
call try_download.bat llama-b13368-bin-win-cpu-x64.zip 20000000 "https://gh-proxy.com/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" "https://ghfast.top/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" "https://ghproxy.net/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" "https://gh.zwy.one/https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" "https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip"
if errorlevel 1 goto fail
tar -xf llama-b13368-bin-win-cpu-x64.zip

:model
if exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf goto done

echo.
echo [2/2] Model DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (~1.12 GB, hf-mirror first)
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
echo Download failed. See speed_notes.md
echo   option 1: double-click winget_llama_server.bat  (install llama.cpp via Microsoft CDN)
echo   option 2: double-click 0_deploy_patient.bat    (no speed limit, slow but resumes)
echo   option 3: use browser / IDM / Thunder with a mirror link
pause
exit /b 1
