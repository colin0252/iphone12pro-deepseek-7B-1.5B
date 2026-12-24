@echo off
chcp 65001>nul
cd /d "%~dp0"

set ZIP=llama-b13368-bin-win-cpu-x64.zip
if not exist "%ZIP%" (
  echo 正在从 GitHub 下载 llama.cpp Windows CPU 版（约 26 MB）...
  curl.exe -L -o "%ZIP%" "https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip"
)
if not exist "%ZIP%" (
  echo 下载失败。请手动到 https://github.com/ggml-org/llama.cpp/releases/tag/b13368
  echo 下载 llama-b13368-bin-win-cpu-x64.zip 放到这个文件夹，再重新运行本脚本。
  pause
  exit /b 1
)
tar -xf "%ZIP%"
echo.
echo 解压完成，当前目录的 exe：
dir /b *.exe
echo.
echo 下一步：2_下载模型.bat
pause
