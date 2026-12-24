@echo off
echo === IPv4 addresses - use the WLAN one in the phone app ===
ipconfig | findstr /i "IPv4"
echo.
echo If there are several: use the one of your Wi-Fi adapter.
pause
