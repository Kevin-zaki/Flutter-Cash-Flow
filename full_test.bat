@echo off
cd C:\laragon\www\cashnote_api

echo Testing with valid credentials...
echo.

echo Login john@example.com / password:
curl -s -X POST http://localhost/cashnote_api/api.php/auth/login -H "Content-Type: application/json" -d "{\"email\":\"john@example.com\",\"password\":\"password\"}" > login_response.json
type login_response.json
echo.
echo.

echo Checking database...
echo. 
curl -s http://localhost/cashnote_api/debug_db.php > db_response.txt
type db_response.txt
