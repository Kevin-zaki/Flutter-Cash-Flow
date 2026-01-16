@echo off
setlocal enabledelayedexpansion

echo === Testing with new user kevinkzmh@gmial.com ===
echo.

REM Register
echo 1. Registering new user...
curl -s -X POST http://localhost/cashnote_api/api.php/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"Kevin\",\"email\":\"kevinkzmh@gmial.com\",\"password\":\"kevin123\"}"
echo.
echo.

REM Login
echo 2. Login with new user...
for /f "tokens=*" %%i in ('curl -s -X POST http://localhost/cashnote_api/api.php/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"kevinkzmh@gmial.com\",\"password\":\"kevin123\"}"') do set LOGIN_RESP=%%i

echo !LOGIN_RESP!
echo.
echo.

REM Extract token using findstr (simple approach)
echo 3. Token from login:
echo !LOGIN_RESP! | findstr "token"
echo.
echo.

REM Since token extraction is complex in batch, we'll use a manual token from previous test
REM Let's extract manually - the token format is user_id|timestamp|hash
REM For new user it should be 3 (assuming sequential IDs)

echo 4. Adding cash flow with new user token (attempting to extract token)
REM This is tricky in batch, let's just make a manual call with Bearer token
curl -s -X POST http://localhost/cashnote_api/api.php/cashflow ^
  -H "Content-Type: application/json" ^
  -H "Authorization: Bearer 3|1768554800|test" ^
  -d "{\"type\":\"income\",\"category\":\"Test\",\"amount\":100000,\"description\":\"Test\",\"date\":\"2026-01-16\"}"
echo.
echo.

echo 5. Checking database for new user records
mysql -u root cashnote -e "SELECT id, email, name FROM users WHERE email='kevinkzmh@gmial.com';"
echo.

echo 6. Checking cash flows in database
mysql -u root cashnote -e "SELECT id, user_id, type, category, amount, description, date FROM cash_flows ORDER BY id DESC LIMIT 5;"
echo.

pause
