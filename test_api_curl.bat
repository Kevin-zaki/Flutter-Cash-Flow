@echo off
REM Testing Register dan Login API endpoints
REM Ensure PHP server is running at localhost:8000 first

echo.
echo ========================================
echo    CashNote API Testing Script
echo ========================================
echo.

REM Test 1: API Status
echo [1] Testing API Status...
curl -s http://localhost:8000/ | jq .
echo.
echo.

REM Test 2: Register New User (Success)
echo [2] Testing REGISTER - New User (Valid)...
curl -s -X POST http://localhost:8000/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"Test User\",\"email\":\"testuser@example.com\",\"password\":\"password123\"}" | jq .
echo.
echo.

REM Test 3: Register Duplicate Email (Should Fail)
echo [3] Testing REGISTER - Duplicate Email (Should Fail)...
curl -s -X POST http://localhost:8000/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"Another User\",\"email\":\"testuser@example.com\",\"password\":\"password123\"}" | jq .
echo.
echo.

REM Test 4: Register with Invalid Email (Should Fail)
echo [4] Testing REGISTER - Invalid Email (Should Fail)...
curl -s -X POST http://localhost:8000/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"Bad Email\",\"email\":\"notanemail\",\"password\":\"password123\"}" | jq .
echo.
echo.

REM Test 5: Register with Short Password (Should Fail)
echo [5] Testing REGISTER - Short Password (Should Fail)...
curl -s -X POST http://localhost:8000/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"Short Pass\",\"email\":\"shortpass@example.com\",\"password\":\"123\"}" | jq .
echo.
echo.

REM Test 6: Login - Valid Credentials
echo [6] Testing LOGIN - Valid Credentials (john@example.com / password123)...
curl -s -X POST http://localhost:8000/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"john@example.com\",\"password\":\"password123\"}" | jq .
echo.
echo.

REM Test 7: Login - Wrong Password
echo [7] Testing LOGIN - Wrong Password (Should Fail)...
curl -s -X POST http://localhost:8000/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"john@example.com\",\"password\":\"wrongpassword\"}" | jq .
echo.
echo.

REM Test 8: Login - Email Not Found
echo [8] Testing LOGIN - Email Not Found (Should Fail)...
curl -s -X POST http://localhost:8000/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"notfound@example.com\",\"password\":\"password123\"}" | jq .
echo.
echo.

echo ========================================
echo    Testing Complete!
echo ========================================
echo.
pause
