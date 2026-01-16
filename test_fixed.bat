@echo off
echo === TESTING API AFTER PASSWORD FIX ===
echo.

echo 1. LOGIN TEST:
curl -s -X POST http://localhost/cashnote_api/api.php/auth/login -H "Content-Type: application/json" -d "{\"email\":\"john@example.com\",\"password\":\"password\"}"
echo.
echo.

echo 2. DASHBOARD TEST:
curl -s -X GET http://localhost/cashnote_api/api.php/dashboard -H "Authorization: Bearer 1|1768550999|abc"
echo.
echo.

echo 3. CASHFLOW GET TEST:
curl -s -X GET http://localhost/cashnote_api/api.php/cashflow -H "Authorization: Bearer 1|1768550999|abc"
echo.
echo.

echo === END TEST ===
