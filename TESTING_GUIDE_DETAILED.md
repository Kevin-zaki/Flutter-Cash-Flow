# 🔑 LOGIN & REGISTER TESTING - STEP BY STEP GUIDE
# Status: DETAILED TESTING PROCEDURE

---

## Prerequisites (Setup Awal)

### 1️⃣ Pastikan Sudah Install:
- ✅ MySQL Server (running)
- ✅ PHP 7.4+ (di PATH atau di xampp folder)
- ✅ Flutter SDK
- ✅ Android Studio + Emulator
- ✅ curl (untuk testing endpoint)
- ✅ jq (untuk format JSON - optional)

### 2️⃣ Verifikasi PATH

Buka PowerShell dan cek:
```powershell
# Check if PHP installed
which php
# atau
Get-Command php

# Check if MySQL installed  
which mysql
# atau
Get-Command mysql
```

Jika tidak found, tambahkan ke PATH:
- PHP: `C:\xampp\php` atau `C:\php\bin`
- MySQL: `C:\xampp\mysql\bin` atau `C:\Program Files\MySQL\MySQL Server 8.0\bin`

---

## TAHAP 1: SETUP DATABASE (ONE TIME ONLY)

### Step 1.1: Buka MySQL Command Line

Option A - Dari XAMPP (Recommended):
```powershell
cd C:\xampp\mysql\bin
mysql -u root
```

Option B - Jika sudah di PATH:
```powershell
mysql -u root
```

### Step 1.2: Jalankan SQL Setup Commands

Paste dan execute satu per satu:

```sql
-- Create Database
CREATE DATABASE IF NOT EXISTS cashnote;
USE cashnote;

-- Create Users Table
CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create Cash Flows Table (untuk nanti)
CREATE TABLE IF NOT EXISTS cash_flows (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  type ENUM('income','expense') NOT NULL,
  category VARCHAR(100) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  description TEXT,
  date DATE NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  INDEX idx_user_date (user_id, date)
);

-- Insert Dummy Users untuk Testing
-- Password: 'password123' (akan di-verify dengan bcrypt backend)
INSERT INTO users (name, email, password) VALUES
('John Doe', 'john@example.com', '$2y$10$n9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36P4/eOm'),
('Jane Smith', 'jane@example.com', '$2y$10$n9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36P4/eOm');

-- Verify data
SELECT * FROM users;
```

### Step 1.3: Verifikasi Database

```sql
SHOW DATABASES;
USE cashnote;
SHOW TABLES;
SELECT * FROM users;
```

Expected output:
```
| id | name      | email             | password                            |
|----|-----------|-------------------|------------------------------------|
| 1  | John Doe  | john@example.com  | $2y$10$n9qo8uLOickgx2ZMRZoMyeIjZA... |
| 2  | Jane Smith| jane@example.com  | $2y$10$n9qo8uLOickgx2ZMRZoMyeIjZA... |
```

**✅ Database siap!**

---

## TAHAP 2: START BACKEND PHP SERVER

### Step 2.1: Open Terminal (PowerShell atau Command Prompt)

```powershell
cd "c:\KULIAH\TUGAS FLUTTER\tugasflutter\backend"
```

### Step 2.2: Start PHP Server

Option A - Manual start:
```powershell
php -S localhost:8000
```

Option B - Menggunakan batch file:
```powershell
..\start_backend.bat
```

### Step 2.3: Expected Output

```
[Date Time] Development Server (http://127.0.0.1:8000)
[Date Time] Listening on http://127.0.0.1:8000
```

**✅ PHP server running di localhost:8000**

### Step 2.4: Keep Terminal Open!

❌ Jangan tutup terminal ini - server harus tetap running untuk testing.

---

## TAHAP 3: TEST API ENDPOINTS (Using CURL)

### ⚠️ PENTING: Buka Terminal BARU (jangan tutup yang untuk PHP server)

### Step 3.1: Test API Status (Confirm Server Running)

```powershell
curl http://localhost:8000/
```

Expected Response:
```json
{
  "status": true,
  "message": "CashNote API is running",
  "version": "1.0.0",
  "endpoints": { ... }
}
```

✅ Jika 200 OK → Server running correctly!
❌ Jika 404 atau connection refused → PHP server tidak running, kembali ke Step 2.2

---

### Step 3.2: TEST REGISTER - VALID USER

```powershell
curl -X POST http://localhost:8000/auth/register `
  -H "Content-Type: application/json" `
  -d '{"name":"Test User 1","email":"testuser1@example.com","password":"password123"}'
```

Expected Response (201 Created):
```json
{
  "status": true,
  "message": "Registration successful",
  "data": {
    "user_id": 3,
    "name": "Test User 1",
    "email": "testuser1@example.com"
  }
}
```

✅ Status `true` + HTTP 201 → **REGISTER SUCCESS**

---

### Step 3.3: TEST REGISTER - MISSING NAME (Validation Error)

```powershell
curl -X POST http://localhost:8000/auth/register `
  -H "Content-Type: application/json" `
  -d '{"email":"test2@example.com","password":"password123"}'
```

Expected Response (422 Unprocessable Entity):
```json
{
  "status": false,
  "message": "Validation error",
  "errors": {
    "name": "Name is required"
  }
}
```

✅ Validation error detected → **VALIDATION WORKING**

---

### Step 3.4: TEST REGISTER - DUPLICATE EMAIL

```powershell
curl -X POST http://localhost:8000/auth/register `
  -H "Content-Type: application/json" `
  -d '{"name":"Another User","email":"john@example.com","password":"password123"}'
```

Expected Response (400 Bad Request):
```json
{
  "status": false,
  "message": "Email already registered",
  "data": null
}
```

✅ Duplicate email rejected → **EMAIL UNIQUENESS ENFORCED**

---

### Step 3.5: TEST REGISTER - INVALID EMAIL

```powershell
curl -X POST http://localhost:8000/auth/register `
  -H "Content-Type: application/json" `
  -d '{"name":"Bad Email","email":"notanemail","password":"password123"}'
```

Expected Response (422 Unprocessable Entity):
```json
{
  "status": false,
  "message": "Validation error",
  "errors": {
    "email": "Valid email is required"
  }
}
```

✅ Invalid email rejected → **EMAIL VALIDATION WORKING**

---

### Step 3.6: TEST REGISTER - SHORT PASSWORD

```powershell
curl -X POST http://localhost:8000/auth/register `
  -H "Content-Type: application/json" `
  -d '{"name":"Short Pass","email":"shortpass@example.com","password":"123"}'
```

Expected Response (422 Unprocessable Entity):
```json
{
  "status": false,
  "message": "Validation error",
  "errors": {
    "password": "Password must be at least 6 characters"
  }
}
```

✅ Short password rejected → **PASSWORD LENGTH VALIDATION WORKING**

---

### Step 3.7: TEST LOGIN - VALID CREDENTIALS

```powershell
curl -X POST http://localhost:8000/auth/login `
  -H "Content-Type: application/json" `
  -d '{"email":"john@example.com","password":"password123"}'
```

Expected Response (200 OK):
```json
{
  "status": true,
  "message": "Login successful",
  "data": {
    "user_id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "token": "1|1737000000|<hash>"
  }
}
```

✅ Login successful + token generated → **LOGIN SUCCESS**

---

### Step 3.8: TEST LOGIN - WRONG PASSWORD

```powershell
curl -X POST http://localhost:8000/auth/login `
  -H "Content-Type: application/json" `
  -d '{"email":"john@example.com","password":"wrongpassword"}'
```

Expected Response (401 Unauthorized):
```json
{
  "status": false,
  "message": "Invalid email or password",
  "data": null
}
```

✅ Wrong password rejected → **PASSWORD VERIFICATION WORKING**

---

### Step 3.9: TEST LOGIN - EMAIL NOT FOUND

```powershell
curl -X POST http://localhost:8000/auth/login `
  -H "Content-Type: application/json" `
  -d '{"email":"notfound@example.com","password":"password123"}'
```

Expected Response (401 Unauthorized):
```json
{
  "status": false,
  "message": "Invalid email or password",
  "data": null
}
```

✅ Email not found rejected → **EMAIL VERIFICATION WORKING**

---

## ✅ CURL TESTING CHECKLIST

- [ ] API Status: 200 OK
- [ ] Register Valid User: 201 Created
- [ ] Register Missing Name: 422 with validation error
- [ ] Register Duplicate Email: 400 with "already registered"
- [ ] Register Invalid Email: 422 with validation error
- [ ] Register Short Password: 422 with validation error
- [ ] Login Valid Credentials: 200 OK with token
- [ ] Login Wrong Password: 401 Unauthorized
- [ ] Login Email Not Found: 401 Unauthorized

**Jika semua checklist ✅ → Backend API siap untuk Flutter testing!**

---

## TAHAP 4: TEST DARI FLUTTER APP

### Step 4.1: Start Flutter App

Buka terminal BARU lagi (total 3 terminal: MySQL, PHP server, Flutter):

```powershell
cd "c:\KULIAH\TUGAS FLUTTER\tugasflutter"
flutter run -d emulator-5554
```

Atau dari Android Studio:
- Run → Run 'app' (dengan emulator sudah running)

### Step 4.2: Monitor Console Output

Di Flutter console, lihat LoggingInterceptor output:

```
📤 REQUEST: POST http://10.0.2.2:8000/auth/register
Headers: {
  content-type: application/json
}
Body: {"name":"Flutter Test","email":"flutter@example.com","password":"flutter123"}

📥 RESPONSE: Status 201
Body: {"status":true,"message":"Registration successful","data":{...}}
```

### Step 4.3: Test Register dari Flutter

1. Buka app → Lihat LoginPage
2. Klik "Register" / "Daftar" button
3. Isi form:
   ```
   Name: Flutter Test User
   Email: flutter@example.com
   Password: flutter123
   Confirm: flutter123
   ```
4. Klik "Register" / "Daftar"

### Step 4.4: Expected Behavior - Register SUCCESS

```
✅ SnackBar: "Registration successful" (hijau/success color)
✅ Redirect ke Dashboard atau Login
✅ Console: POST 201 Created response visible
✅ User icon / greeting menunjukkan user baru
```

### Step 4.5: Expected Behavior - Register FAILURE

```
❌ SnackBar: Error message (merah/error color)
❌ Tetap di Register page
❌ Bisa retry
```

### Step 4.6: Test Login dari Flutter

1. Dari LoginPage
2. Isi form:
   ```
   Email: flutter@example.com
   Password: flutter123
   ```
3. Klik "Login" / "Masuk"

### Step 4.7: Expected Behavior - Login SUCCESS

```
✅ SnackBar: "Login successful" (hijau/success color)
✅ Redirect ke DashboardPage
✅ User greeting: "Halo, Flutter Test User"
✅ Console: POST 200 OK response visible
```

### Step 4.8: Expected Behavior - Login FAILURE

```
❌ SnackBar: "Invalid email or password" (merah/error color)
❌ Tetap di LoginPage
❌ Bisa retry
```

---

## TAHAP 5: VERIFIKASI DATABASE

### Step 5.1: Check Users Table

Dari MySQL command line:

```sql
USE cashnote;
SELECT id, name, email, created_at FROM users ORDER BY created_at DESC;
```

Expected output (setelah registrasi user baru):
```
| id | name               | email                  | created_at          |
|----|-------------------|------------------------|---------------------|
| 3  | Test User 1       | testuser1@example.com  | 2026-01-16 15:30:00 |
| 4  | Flutter Test User | flutter@example.com    | 2026-01-16 15:45:00 |
| 1  | John Doe          | john@example.com       | 2026-01-16 10:00:00 |
| 2  | Jane Smith        | jane@example.com       | 2026-01-16 10:00:00 |
```

### Step 5.2: Verify Password Hashing

```sql
SELECT email, password FROM users WHERE email = 'flutter@example.com';
```

Expected:
- Password field harus dimulai dengan `$2y$10$` (bcrypt hash)
- BUKAN plain text
- BUKAN visible password

### Step 5.3: Check Password Hashing Format

✅ Correct: `$2y$10$n9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36P4/eOm`
❌ Wrong: `flutter123` (plain text)
❌ Wrong: `flutter123` (MD5)

---

## ✅ FLUTTER TESTING CHECKLIST

- [ ] Register user baru: Redirect ke Dashboard
- [ ] Login dengan registered user: Redirect ke Dashboard
- [ ] User greeting menampilkan nama yang benar
- [ ] Console shows 201/200 responses
- [ ] New user appears di database
- [ ] Password di database adalah bcrypt hash
- [ ] Login dengan wrong password: Error message
- [ ] Logout: Redirect ke Login

---

## TROUBLESHOOTING

### ❌ Error: `curl: command not found`
**Solusi**: 
- Install curl untuk Windows: `choco install curl`
- Atau gunakan PowerShell native: `Invoke-WebRequest` (lebih rumit)
- Atau test dengan Postman GUI

### ❌ Error: `mysql: command not found`
**Solusi**:
- Setup PATH ke MySQL bin folder
- Atau use XAMPP built-in MySQL

### ❌ Error: `php: command not found`
**Solusi**:
- Setup PATH ke PHP folder
- Atau use XAMPP built-in PHP

### ❌ Error: `Connection refused` di curl test
**Solusi**:
- Pastikan PHP server masih running di Terminal yang lain
- Check: `http://localhost:8000/` harusnya bisa diakses

### ❌ Error: `CORS Error` di Flutter
**Solusi**:
- Backend index.php sudah punya CORS headers
- Pastikan baseUrl di api_service.dart benar: `http://10.0.2.2:8000`

### ❌ Error: `Database connection failed`
**Solusi**:
- Pastikan MySQL running
- Pastikan database `cashnote` sudah dibuat
- Check credentials di `backend/config/database.php`

### ❌ Error: `Email already registered` (saat register)
**Solusi**:
- Gunakan email yang belum pernah didaftar
- Atau clear database dan setup ulang

### ❌ Error: Password tidak cocok (login)
**Solusi**:
- Double-check password (case sensitive)
- Dummy user password: `password123` (bukan text asli)

---

## QUICK REFERENCE

### Terminal Commands

```bash
# MySQL: Create database
mysql -u root -e "CREATE DATABASE IF NOT EXISTS cashnote;"

# PHP: Start server
cd backend && php -S localhost:8000

# Flutter: Run app
flutter run -d emulator-5554

# cURL: Test API
curl -X POST http://localhost:8000/auth/register -H "Content-Type: application/json" -d '{"name":"Test","email":"test@example.com","password":"password123"}'
```

### Important Files

- Database setup: `database/cashnote.sql`
- Backend: `backend/index.php` (entry point)
- Auth Controller: `backend/controllers/AuthController.php`
- API Service: `lib/services/api_service.dart`
- Auth Provider: `lib/providers/auth_provider.dart`
- Login Page: `lib/pages/login_page.dart`
- Register Page: `lib/pages/register_page.dart`

### Key URLs

- Backend: `http://localhost:8000` (manual) / `http://10.0.2.2:8000` (emulator)
- Database: `localhost` (root user, no password)
- Register Endpoint: `POST /auth/register`
- Login Endpoint: `POST /auth/login`

---

## FINAL SUCCESS CRITERIA

✅ **Semua ini harus berhasil:**

1. Database `cashnote` exist dengan tabel `users`
2. PHP server running di `localhost:8000`
3. API endpoints respond dengan benar (201, 200, 401, 422)
4. Flutter app bisa register user baru
5. Flutter app bisa login dengan registered user
6. New users tersimpan di database dengan password di-hash
7. User bisa logout dan login lagi
8. Error messages muncul dengan benar

---

**Last Updated**: 2026-01-16
**Status**: READY FOR DETAILED TESTING
**Next Step**: Follow TAHAP 1-5 secara berurutan!
