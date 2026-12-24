@echo off
net session >nul 2>&1
if errorlevel 1 (
  echo Please RIGHT-CLICK this file and choose "Run as administrator".
  pause
  exit /b 1
)
netsh advfirewall firewall add rule name="llama-server 8080" dir=in action=allow protocol=TCP localport=8080
echo Done: inbound TCP port 8080 allowed.
pause
