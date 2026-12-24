@echo off
echo Checking http://localhost:8080/health ...
curl.exe -s -o - http://localhost:8080/health
echo.
echo.
echo If you see an error above: llama-server is not running yet (or still loading).
pause
