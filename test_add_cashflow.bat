@echo off
REM Test add cash flow endpoint

echo Testing Add Cash Flow...

setlocal enabledelayedexpansion

REM First get token
echo Getting token...
for /f "tokens=*" %%i in ('curl -s -X POST http://localhost/cashnote_api/api.php/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"john@example.com\",\"password\":\"password\"}" ^
  ^| findstr "token"') do set TOKEN=%%i

echo Token response: !TOKEN!

REM Then add cash flow
echo.
echo Adding Cash Flow...
curl -X POST http://localhost/cashnote_api/api.php/cashflow ^
  -H "Content-Type: application/json" ^
  -H "Authorization: Bearer 1|1768554462|b11ac5930f0a44d5bd4467fce854c27f8e5a47904029b8d8896c3aa77be9a7f1" ^
  -d "{\"type\":\"income\",\"category\":\"Salary\",\"amount\":5000000,\"description\":\"Monthly salary\",\"date\":\"2026-01-16\"}"

echo.
echo.
echo Getting all cash flows...
curl -X GET http://localhost/cashnote_api/api.php/cashflow ^
  -H "Authorization: Bearer 1|1768554462|b11ac5930f0a44d5bd4467fce854c27f8e5a47904029b8d8896c3aa77be9a7f1"

echo.
echo Test complete
pause
