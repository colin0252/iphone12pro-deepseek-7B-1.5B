@echo off
chcp 65001>nul
cd /d "%~dp0"
if not exist llama-server.exe (
  echo 没找到 llama-server.exe，请先运行 1_下载llama-server.bat
  pause
  exit /b 1
)
if not exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (
  echo 没找到模型，请先运行 2_下载模型.bat
  pause
  exit /b 1
)
echo.
echo === 启动 llama-server，端口 8080 ===
echo 另开一个窗口跑 查IP.bat 看本机 IP，然后 iPhone 上填 http://IP:8080
echo 这个窗口不要关；关掉服务就没了。
echo.
llama-server.exe -m DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf --host 0.0.0.0 --port 8080 -c 2048 -t 4 -np 1
pause
