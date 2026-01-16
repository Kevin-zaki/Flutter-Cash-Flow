# CashNote Login & Register Testing Guide

**Fokus**: Login dan Register (auth only) - Testing secara terperinci

---

## TAHAP 1: Setup Database

### 1.1 Setup Database dengan PHP Script

```bash
cd backend
php setup.php
```

Output yang diharapkan:
```
✓ Database 'cashnote' created successfully
✓ Table 'users' created successfully
✓ Table 'cash_flows' created successfully
✓ Dummy users inserted
✓ Dummy cash flows inserted
✓ Database setup completed successfully!
```

**Dummy Users untuk Testing:**
- Email: `john@example.com` | Password: `password123`
- Email: `jane@example.com` | Password: `password123`
- Email: `testuser@example.com` | Password: `password123` (akan dibuat saat test)

---

## TAHAP 2: Jalankan Backend Server

### 2.1 Start PHP Built-in Server

```bash
cd backend
php -S localhost:8000
```

Atau gunakan batch file:
```bash
start_backend.bat
```

Output yang diharapkan:
```
[Time] Development Server (http://127.0.0.1:8000)
[Time] Listening on http://127.0.0.1:8000
```

**Port**: `localhost:8000` (untuk testing manual)
**Dari Android Studio Emulator**: `10.0.2.2:8000` (sudah dikonfigurasi di api_service.dart)

---

## TAHAP 3: Test API Endpoints dengan CURL

### 3.1 Gunakan Test Script

```bash
test_api_curl.bat
```

Atau manual test dengan curl commands di bawah.

### 3.2 Manual Testing

#### A. Test API Status (Endpoint Running?)

```bash
curl http://localhost:8000/
```

Response:
```json
{
  "status": true,
  "message": "CashNote API is running",
  "version": "1.0.0",
  "endpoints": {
    "POST /auth/register": "Register new user",
    "POST /auth/login": "Login user",
    ...
  }
}
```

---

#### B. Test REGISTER - Success Case

**Request:**
```bash
curl -X POST http://localhost:8000/auth/register \
  -H "Content-Type: application/json" \
  -d "{
    \"name\":\"New User\",
    \"email\":\"newuser@example.com\",
    \"password\":\"password123\"
  }"
```

**Expected Response (201 Created):**
```json
{
  "status": true,
  "message": "Registration successful",
  "data": {
    "user_id": 3,
    "name": "New User",
    "email": "newuser@example.com"
  }
}
```

---

#### C. Test REGISTER - Validation Error

**Request (Missing name):**
```bash
curl -X POST http://localhost:8000/auth/register \
  -H "Content-Type: application/json" \
  -d "{
    \"email\":\"test@example.com\",
    \"password\":\"password123\"
  }"
```

**Expected Response (422 Unprocessable Entity):**
```json
{
  "status": false,
  "message": "Validation error",
  "errors": {
    "name": "Name is required"
  }
}
```

---

#### D. Test REGISTER - Invalid Email

**Request:**
```bash
curl -X POST http://localhost:8000/auth/register \
  -H "Content-Type: application/json" \
  -d "{
    \"name\":\"Bad Email\",
    \"email\":\"notanemail\",
    \"password\":\"password123\"
  }"
```

**Expected Response (422):**
```json
{
  "status": false,
  "message": "Validation error",
  "errors": {
    "email": "Valid email is required"
  }
}
```

---

#### E. Test REGISTER - Duplicate Email

**Request (register dengan email yang sudah ada):**
```bash
curl -X POST http://localhost:8000/auth/register \
  -H "Content-Type: application/json" \
  -d "{
    \"name\":\"Another User\",
    \"email\":\"john@example.com\",
    \"password\":\"password123\"
  }"
```

**Expected Response (400 Bad Request):**
```json
{
  "status": false,
  "message": "Email already registered",
  "data": null
}
```

---

#### F. Test LOGIN - Success Case

**Request (login dengan existing user):**
```bash
curl -X POST http://localhost:8000/auth/login \
  -H "Content-Type: application/json" \
  -d "{
    \"email\":\"john@example.com\",
    \"password\":\"password123\"
  }"
```

**Expected Response (200 OK):**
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

---

#### G. Test LOGIN - Wrong Password

**Request:**
```bash
curl -X POST http://localhost:8000/auth/login \
  -H "Content-Type: application/json" \
  -d "{
    \"email\":\"john@example.com\",
    \"password\":\"wrongpassword\"
  }"
```

**Expected Response (401 Unauthorized):**
```json
{
  "status": false,
  "message": "Invalid email or password",
  "data": null
}
```

---

#### H. Test LOGIN - Email Not Found

**Request:**
```bash
curl -X POST http://localhost:8000/auth/login \
  -H "Content-Type: application/json" \
  -d "{
    \"email\":\"notfound@example.com\",
    \"password\":\"password123\"
  }"
```

**Expected Response (401 Unauthorized):**
```json
{
  "status": false,
  "message": "Invalid email or password",
  "data": null
}
```

---

## TAHAP 4: Test dari Flutter App (Android Studio Emulator)

### 4.1 Start Flutter App

```bash
flutter run -d emulator-5554
```

Atau dari Android Studio: Run > Run 'app'

### 4.2 Monitoring HTTP Requests

Buka Flutter console dan lihat LoggingInterceptor output. Setiap API call akan menampilkan:

```
📤 REQUEST: POST http://10.0.2.2:8000/auth/register
Headers: {content-type: application/json, ...}
Body: {"name":"Test","email":"test@example.com","password":"password123"}

📥 RESPONSE: 201 Created
Body: {"status":true,"message":"Registration successful",...}
```

### 4.3 Test Register Flow

1. Buka app
2. Lihat LoginPage
3. Klik "Register" / "Daftar"
4. Isi form:
   - Name: `Test Flutter User`
   - Email: `flutter@example.com`
   - Password: `flutter123`
   - Confirm Password: `flutter123`
5. Klik "Register" / "Daftar"
6. Harapkan:
   - Success message
   - Redirect ke LoginPage atau langsung DashboardPage
   - **PENTING**: Cek database apakah user tersimpan

### 4.4 Test Login Flow

1. Dari LoginPage (atau setelah register)
2. Isi email dan password
3. Klik "Login" / "Masuk"
4. Harapkan:
   - Success message
   - Redirect ke DashboardPage
   - User data tersimpan di SharedPreferences

---

## TAHAP 5: Verifikasi Database

### 5.1 Query Users Table

Menggunakan MySQL client:

```sql
SELECT id, name, email, created_at FROM users;
```

Expected output setelah successful registrations:
```
| id | name                | email                    | created_at          |
|----|---------------------|--------------------------|---------------------|
| 1  | John Doe            | john@example.com         | 2026-01-16 10:00:00 |
| 2  | Jane Smith          | jane@example.com         | 2026-01-16 10:00:00 |
| 3  | New User            | newuser@example.com      | 2026-01-16 10:05:00 |
| 4  | Test Flutter User   | flutter@example.com      | 2026-01-16 10:15:00 |
```

### 5.2 Verify Passwords

Password hashing:
```sql
SELECT id, email, password FROM users WHERE email = 'flutter@example.com';
```

Password seharusnya di-hash dengan bcrypt (format: `$2y$10$...`), bukan plain text.

---

## Troubleshooting

### Error 404 Bad Response

**Kemungkinan Penyebab:**
1. PHP server tidak running → Jalankan `php -S localhost:8000` di folder backend
2. URL salah → Pastikan `http://10.0.2.2:8000` di api_service.dart
3. Endpoint path salah → Pastikan `/auth/register` dan `/auth/login`

**Solusi:**
- Cek console output di terminal saat start server
- Lihat LoggingInterceptor di Flutter console untuk melihat exact URL
- Test dengan curl terlebih dahulu untuk isolate backend issue

### Database Connection Error

**Kemungkinan Penyebab:**
1. MySQL server tidak running
2. Database `cashnote` belum dibuat → Jalankan `php setup.php`
3. Password atau hostname salah di `backend/config/database.php`

**Solusi:**
- Jalankan setup.php: `php backend/setup.php`
- Verifikasi MySQL running
- Check database.php configuration

### Duplicate Key Error on Register

**Kemungkinan Penyebab:**
- Email sudah terdaftar

**Solusi:**
- Gunakan email unik untuk test
- Atau clear database dan jalankan setup.php lagi

---

## Success Criteria ✓

- [x] API Status endpoint returns 200 OK
- [x] Register valid user returns 201 Created
- [x] Register duplicate email returns 400 Bad Request
- [x] Register invalid email returns 422 Unprocessable Entity
- [x] Login valid credentials returns 200 OK with token
- [x] Login invalid credentials returns 401 Unauthorized
- [x] New users appear in database after registration
- [x] Passwords are bcrypt hashed (not plain text)
- [x] Flutter app can call register endpoint successfully
- [x] Flutter app can call login endpoint successfully
- [x] User data persists to SharedPreferences after login
- [x] App redirects to DashboardPage after successful login

---

## Quick Reference Commands

```bash
# Setup database
cd backend && php setup.php

# Start PHP server
cd backend && php -S localhost:8000

# Test API with curl script
test_api_curl.bat

# Start Flutter app
flutter run -d emulator-5554

# Check database
mysql -u root -e "SELECT * FROM cashnote.users;"
```

---

**Last Updated**: 2026-01-16
**Status**: Ready for Testing
