@echo off
setlocal EnableDelayedExpansion
echo =====================================================
echo  Clash port speed test (5 MB sample from GitHub)
echo =====================================================
echo.
for %%P in (7890 7897 7891 7892 10809 10808 1080 2080 8080) do (
  for /f "delims=" %%S in ('curl.exe -s -m 25 -x http://127.0.0.1:%%P -r 0-5000000 -o nul -w "%%{speed_download}" "https://github.com/ggml-org/llama.cpp/releases/download/b13368/llama-b13368-bin-win-cpu-x64.zip" 2^>nul') do (
    echo   port %%P : %%S bytes/sec
  )
)
echo.
echo If a port shows e.g. 5000000 (=5 MB/s), use it:
echo   0_deploy_clash.bat 7890
echo (also try different nodes in Clash, then run this again)
pause
