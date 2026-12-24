@echo off
chcp 65001>nul
echo 需要右键「以管理员身份运行」。
netsh advfirewall firewall add rule name="llama-server 8080" dir=in action=allow protocol=TCP localport=8080
echo.
echo 已添加入站规则：TCP 8080
pause
