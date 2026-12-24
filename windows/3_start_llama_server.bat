@echo off
cd /d "%~dp0"

set "LS="
if exist llama-server.exe set "LS=llama-server.exe"
if not defined LS (
  for /f "delims=" %%i in ('where llama-server 2^>nul') do if not defined LS set "LS=%%i"
)
if not defined LS (
  echo llama-server not found. Run 0_deploy.bat or winget_llama_server.bat first.
  pause
  exit /b 1
)
if not exist DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf (
  echo Model not found - run 0_deploy.bat first.
  pause
  exit /b 1
)
echo.
echo === Starting llama-server on port 8080 ===
echo Using: %LS%
echo Run check_ip.bat in another window, then use http://YOUR-IP:8080 in the iPhone app.
echo Keep this window open. Press Ctrl+C to stop.
echo.
"%LS%" -m DeepSeek-R1-Distill-Qwen-1.5B-Q4_K_M.gguf --host 0.0.0.0 --port 8080 -c 2048 -t 4 -np 1
pause
