@echo off
cd /d "%~dp0"
set PYTHONUNBUFFERED=1
echo Bed pusher diagnostic - do not close, finishes in about 30 s
echo === %date% %time% > diag-result.txt
echo --- web page check >> diag-result.txt
curl.exe -s -o NUL -m 8 -w "GET / -> HTTP %%{http_code}\n" http://bed-pusher.local/ >> diag-result.txt 2>&1
start "" /b cmd /c ".\esphome-env\Scripts\esphome.exe logs bed-pusher.yaml --device bed-pusher.local > diag-log.txt 2>&1"
timeout /t 8 /nobreak > NUL
echo --- press Test up servo %time% >> diag-result.txt
curl.exe -s -m 8 -X POST -d "" -w " -> HTTP %%{http_code}\n" "http://bed-pusher.local/button/Test%%20up%%20servo/press" >> diag-result.txt 2>&1
curl.exe -s -m 8 -X POST -d "" -w " -> HTTP %%{http_code}\n" "http://bed-pusher.local/button/test_up_servo/press" >> diag-result.txt 2>&1
timeout /t 5 /nobreak > NUL
echo --- press Test down servo %time% >> diag-result.txt
curl.exe -s -m 8 -X POST -d "" -w " -> HTTP %%{http_code}\n" "http://bed-pusher.local/button/Test%%20down%%20servo/press" >> diag-result.txt 2>&1
curl.exe -s -m 8 -X POST -d "" -w " -> HTTP %%{http_code}\n" "http://bed-pusher.local/button/test_down_servo/press" >> diag-result.txt 2>&1
timeout /t 6 /nobreak > NUL
taskkill /im esphome.exe /f > NUL 2>&1
echo --- done %time% >> diag-result.txt
echo Done.
