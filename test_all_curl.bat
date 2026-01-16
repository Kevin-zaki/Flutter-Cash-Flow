@echo off
echo.
echo === TESTING CASHNOTE API ===
echo.

REM Test 1: Login
echo 1. Testing LOGIN endpoint...
curl -X POST http://localhost/cashnote_api/api.php/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"john@example.com\",\"password\":\"password\"}" -s

echo.
echo.

REM Test 2: Get Dashboard  
echo 2. Testing DASHBOARD endpoint...
curl -X GET http://localhost/cashnote_api/api.php/dashboard ^
  -H "Content-Type: application/json" ^
  -H "Authorization: Bearer test_token" -s

echo.
echo.

REM Test 3: Get Cash Flows
echo 3. Testing GET CASHFLOWS endpoint...
curl -X GET http://localhost/cashnote_api/api.php/cashflow ^
  -H "Content-Type: application/json" ^
  -H "Authorization: Bearer test_token" -s

echo.
echo.

REM Test 4: Check api.php status
echo 4. Testing api.php direct access...
curl http://localhost/cashnote_api/api.php -s

echo.
echo === END TEST ===
