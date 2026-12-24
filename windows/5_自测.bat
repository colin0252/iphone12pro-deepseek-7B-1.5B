@echo off
chcp 65001>nul
echo 测试本机 llama-server 的 /health：
curl.exe -s http://localhost:8080/health
echo.
echo （连不上 = llama-server 没启动，或还在加载模型）
pause
