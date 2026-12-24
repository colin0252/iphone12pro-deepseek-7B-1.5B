@echo off
chcp 65001>nul
cd /d "%~dp0"
echo ====================================================
echo  Windows 一键部署：llama-server + DeepSeek-R1-1.5B
echo  目标：ThinkPad X260 / Win10 x64 / 8GB
echo ====================================================

if not exist llama-server.exe (
  echo [1/2] 下载 llama.cpp Windows CPU 版（b13368，约 26MB）...
  curl.exe -L -o llama-b13368-bin-win-cpu-x64.zip "https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip"
  if not exist llama-b13368-bin-win-cpu-x64.zip (
    echo 下载失败！手动下载放到本目录：
    echo   https://github.com/ggml-org/llama.cpp/releases/tag/b13368
    echo   llama-b13368-bin-win-cpu-x64.zip
    pause
    exit /b 1
  )
  tar -xf llama-b13368-bin-win-cpu-x64.zip
) else (
  echo [1/2] llama-server.exe 已存在，跳过。
)

if not exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (
  echo [2/2] 下载模型 1.12GB（hf-mirror，可断点续传）...
  curl.exe -L -C - -o DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf "https://hf-mirror.com/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true"
) else (
  echo [2/2] 模型已存在，跳过。
)

echo.
echo 检查结果：
dir /b llama-server.exe
dir /b DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf
echo.
echo 下一步：
echo   1) 右键「以管理员身份运行」 4_防火墙放行.bat
echo   2) 双击 3_启动llama-server.bat
echo   3) 双击 查IP.bat 看本机 IP（手机里要填 http://IP:8080）
pause
