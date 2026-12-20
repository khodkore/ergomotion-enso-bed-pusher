@echo off
cd /d "%~dp0"
echo Flashing bed-pusher over Wi-Fi...
".\esphome-env\Scripts\esphome.exe" run bed-pusher.yaml --device bed-pusher.local --no-logs
echo.
echo Finished. Look above for "Successfully uploaded program".
pause
