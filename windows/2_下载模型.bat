@echo off
chcp 65001>nul
cd /d "%~dp0"
if exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (
  echo 模型已存在，跳过下载。
  pause
  exit /b 0
)
echo 从 hf-mirror 下载 DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf（1.12 GB，支持断点续传）...
curl.exe -L -C - -o DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf "https://hf-mirror.com/bartowski/DeepSeek-R1-Distill-Qwen-1.5B-GGUF/resolve/main/DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf?download=true"
dir DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf
echo 下一步：4_防火墙放行.bat（管理员）→ 3_启动llama-server.bat
pause
