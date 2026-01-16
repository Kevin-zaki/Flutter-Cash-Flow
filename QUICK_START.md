# 🚀 QUICK START CHECKLIST - LOGIN & REGISTER TESTING

## 📋 Sebelum Mulai
- [ ] MySQL Server sudah install dan running
- [ ] PHP sudah install (di PATH atau XAMPP)
- [ ] Buka 3 terminals (untuk MySQL, PHP, Flutter)
- [ ] Android Studio emulator ready

---

## 🎯 TAHAP 1: DATABASE SETUP (One Time)

**Terminal 1 - MySQL**

```bash
cd C:\xampp\mysql\bin
mysql -u root
```

**Paste ini ke MySQL:**
```sql
CREATE DATABASE IF NOT EXISTS cashnote;
USE cashnote;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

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

INSERT INTO users (name, email, password) VALUES
('John Doe', 'john@example.com', '$2y$10$n9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36P4/eOm'),
('Jane Smith', 'jane@example.com', '$2y$10$n9qo8uLOickgx2ZMRZoMyeIjZAgcg7b3XeKeUxWdeS86E36P4/eOm');

SELECT * FROM users;
```

**✅ Database siap**

---

## 🎯 TAHAP 2: START PHP BACKEND

**Terminal 2 - PowerShell**

```bash
cd "c:\KULIAH\TUGAS FLUTTER\tugasflutter\backend"
php -S localhost:8000
```

**Output:**
```
Development Server (http://127.0.0.1:8000)
Listening on http://127.0.0.1:8000
```

**✅ Jangan tutup terminal ini!**

---

## 🎯 TAHAP 3: TEST CURL (Verify Backend)

**Terminal 3 - PowerShell** (BARU)

Test API status:
```bash
curl http://localhost:8000/
```

**Expected: 200 OK response dengan endpoints list**

---

## 🎯 TAHAP 4: CURL TEST CASES

**Copy-Paste setiap test satu per satu:**

### Test 1: Register Valid User
```powershell
curl -X POST http://localhost:8000/auth/register `
  -H "Content-Type: application/json" `
  -d '{"name":"Test User","email":"test@example.com","password":"password123"}'
```
**Expected: `"status": true` + `201 Created`** ✅

### Test 2: Register Duplicate Email
```powershell
curl -X POST http://localhost:8000/auth/register `
  -H "Content-Type: application/json" `
  -d '{"name":"Duplicate","email":"john@example.com","password":"password123"}'
```
**Expected: `"message": "Email already registered"` + `400`** ✅

### Test 3: Login Valid
```powershell
curl -X POST http://localhost:8000/auth/login `
  -H "Content-Type: application/json" `
  -d '{"email":"john@example.com","password":"password123"}'
```
**Expected: `"status": true` + `"token": "..."` + `200`** ✅

### Test 4: Login Wrong Password
```powershell
curl -X POST http://localhost:8000/auth/login `
  -H "Content-Type: application/json" `
  -d '{"email":"john@example.com","password":"wrongpassword"}'
```
**Expected: `"message": "Invalid email or password"` + `401`** ✅

---

## 🎯 TAHAP 5: FLUTTER APP TEST

**Terminal 3 - PowerShell** (atau baru):

```bash
cd "c:\KULIAH\TUGAS FLUTTER\tugasflutter"
flutter run -d emulator-5554
```

**Wait untuk app running...**

### Test Register dari App

1. Lihat LoginPage
2. Klik "Register"
3. Isi:
   - Name: `Flutter Test`
   - Email: `flutter@example.com`
   - Password: `flutter123`
   - Confirm: `flutter123`
4. Klik "Register"

**Expected:**
- ✅ Muncul success message
- ✅ Redirect ke Dashboard
- ✅ Lihat user greeting
- ✅ Check console: POST 201 response visible

### Test Login dari App

1. Klik "Logout" (jika ada) atau restart app
2. Lihat LoginPage
3. Isi:
   - Email: `flutter@example.com`
   - Password: `flutter123`
4. Klik "Login"

**Expected:**
- ✅ Muncul success message
- ✅ Redirect ke Dashboard
- ✅ User greeting: "Halo, Flutter Test"
- ✅ Check console: POST 200 response visible

---

## 🎯 TAHAP 6: VERIFY DATABASE

**Terminal 1 - MySQL**:

```sql
USE cashnote;
SELECT id, name, email, created_at FROM users ORDER BY id DESC;
```

**Expected: Baru user muncul!**
```
flutter@example.com - Flutter Test - 2026-01-16 15:45:00
test@example.com    - Test User   - 2026-01-16 15:30:00
john@example.com    - John Doe    - ...
jane@example.com    - Jane Smith  - ...
```

---

## ✅ FINAL CHECKLIST

- [ ] Database created
- [ ] PHP server running
- [ ] curl test: API status 200
- [ ] curl test: Register 201
- [ ] curl test: Login 200
- [ ] Flutter app: Register success
- [ ] Flutter app: Login success
- [ ] Database: New users persisted
- [ ] Console: HTTP logs visible

---

## ❌ JIKA ADA ERROR

### "Connection refused" di curl
- [ ] PHP server masih running di Terminal 2?
- [ ] Coba: `http://localhost:8000/` di browser

### "Bad response 404" di Flutter
- [ ] Baseurl di `lib/services/api_service.dart` = `http://10.0.2.2:8000` ?
- [ ] PHP server running?
- [ ] Emulator bisa ping 10.0.2.2?

### "Database connection failed"
- [ ] MySQL running?
- [ ] Database `cashnote` exist? (`SHOW DATABASES;`)
- [ ] Check `backend/config/database.php` password

### "Email already registered"
- [ ] Gunakan email baru (belum terdaftar)
- [ ] Atau clear database dan setup ulang

---

## 📚 DETAILED GUIDE

Baca file ini untuk lebih detail:
- `TESTING_GUIDE_DETAILED.md` - Full step-by-step guide
- `LOGIN_REGISTER_TESTING_GUIDE.md` - API reference
- `AUTH_SETUP_GUIDE.md` - Setup walkthrough

---

**Status**: READY TO TEST
**Fokus**: LOGIN & REGISTER ONLY
**Next**: Start dengan TAHAP 1!
