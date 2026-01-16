@echo off
echo === TESTING API WITH TOKEN FIX ===
echo.

REM First login to get token
echo 1. Getting token from LOGIN:
for /f "tokens=*" %%i in ('curl -s -X POST http://localhost/cashnote_api/api.php/auth/login -H "Content-Type: application/json" -d "{\"email\":\"john@example.com\",\"password\":\"password\"}" ^| findstr "token"') do set TOKEN_LINE=%%i
echo %TOKEN_LINE%
echo.

REM Extract token manually for testing
set TOKEN=1|1768551649|632bdd68de1dfd88743eddce70e538c000819376b97fe44310b3351d3022ba0d

echo Using token: %TOKEN%
echo.
echo.

echo 2. DASHBOARD TEST with token:
curl -s -X GET http://localhost/cashnote_api/api.php/dashboard -H "Authorization: Bearer %TOKEN%"
echo.
echo.

echo 3. CASHFLOW GET TEST with token:
curl -s -X GET http://localhost/cashnote_api/api.php/cashflow -H "Authorization: Bearer %TOKEN%"
echo.
echo.

echo 4. ADD CASHFLOW TEST:
curl -s -X POST http://localhost/cashnote_api/api.php/cashflow -H "Content-Type: application/json" -H "Authorization: Bearer %TOKEN%" -d "{\"type\":\"income\",\"category\":\"Salary\",\"amount\":5000000,\"description\":\"Monthly salary\",\"date\":\"2026-01-16\"}"
echo.
echo.

echo === END TEST ===
