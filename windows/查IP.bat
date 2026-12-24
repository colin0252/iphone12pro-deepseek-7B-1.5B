@echo off
chcp 65001>nul
echo 本机 IPv4 地址（iPhone 上要填这个）：
ipconfig | findstr /i "IPv4"
echo.
echo 全部网卡地址：
ipconfig | findstr /i "IPv4 IPv6"
pause
