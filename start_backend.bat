@echo off
REM Start PHP Built-in Server for CashNote API

echo Starting CashNote PHP API Server...
echo.
echo Server will run at: http://localhost:8000
echo API Base URL: http://localhost:8000
echo.
echo For Flutter Emulator, use: http://10.0.2.2:8000
echo.

cd /d "%~dp0backend"

php -S localhost:8000 -t .

pause
