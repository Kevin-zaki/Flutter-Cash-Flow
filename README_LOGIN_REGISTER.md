# CashNote - Login & Register Testing

**Current Status**: ✅ Ready for detailed testing  
**Focus Area**: Login & Register authentication only  
**Platform**: Flutter + PHP Backend + MySQL Database

---

## 🎯 What's Ready

### Backend API (Ready to Test)
- ✅ PHP REST API with login & register endpoints
- ✅ MySQL database schema with users table
- ✅ Password hashing with bcrypt
- ✅ Input validation & error handling
- ✅ CORS configured for Android emulator

### Flutter App (Ready to Test)
- ✅ Login page with email/password form
- ✅ Register page with validation
- ✅ Auth provider with SharedPreferences persistence
- ✅ HTTP client configured for Android Studio emulator (10.0.2.2:8000)
- ✅ Error/success feedback with SnackBars

### Testing Guides (Ready to Follow)
- ✅ `QUICK_START.md` - 5-minute quick reference
- ✅ `TESTING_GUIDE_DETAILED.md` - Complete step-by-step
- ✅ `IMPLEMENTATION_SUMMARY.md` - Full technical overview
- ✅ `test_api_curl.bat` - Automated API tests

---

## 🚀 Quick Start (3 Steps)

### 1. Setup Database (First Time Only)

Open MySQL:
```bash
mysql -u root
```

Run these SQL commands:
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

### 2. Start PHP Backend

Open Terminal:
```bash
cd backend
php -S localhost:8000
```

Wait for:
```
Development Server (http://127.0.0.1:8000)
Listening on http://127.0.0.1:8000
```

**Keep this terminal open!**

### 3. Run Flutter App

Open new Terminal:
```bash
flutter run -d emulator-5554
```

**Done!** App is running with backend API.

---

## 🧪 Test Cases

### Test 1: API Status Check
```bash
curl http://localhost:8000/
```
Expected: 200 OK with endpoints list

### Test 2: Register New User
```bash
curl -X POST http://localhost:8000/auth/register ^
  -H "Content-Type: application/json" ^
  -d "{\"name\":\"Test\",\"email\":\"test@example.com\",\"password\":\"password123\"}"
```
Expected: 201 Created with user data

### Test 3: Login Valid User
```bash
curl -X POST http://localhost:8000/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"john@example.com\",\"password\":\"password123\"}"
```
Expected: 200 OK with token

### Test 4: Login Invalid Password
```bash
curl -X POST http://localhost:8000/auth/login ^
  -H "Content-Type: application/json" ^
  -d "{\"email\":\"john@example.com\",\"password\":\"wrongpassword\"}"
```
Expected: 401 Unauthorized

---

## 📋 Checklist for Success

- [ ] MySQL database `cashnote` created
- [ ] Tables `users` created with test data
- [ ] PHP server running at `localhost:8000`
- [ ] curl test API status returns 200
- [ ] curl test register returns 201
- [ ] curl test login returns 200
- [ ] Flutter app starts without errors
- [ ] Register page displays correctly
- [ ] Login page displays correctly
- [ ] Can register new user from app
- [ ] Can login with registered user
- [ ] New user appears in database
- [ ] User passwords are bcrypt hashed

---

## 📚 Documentation Files

| File | Purpose | Time |
|------|---------|------|
| `QUICK_START.md` | 5-minute overview & commands | 5 min |
| `TESTING_GUIDE_DETAILED.md` | Complete step-by-step guide | 30 min |
| `IMPLEMENTATION_SUMMARY.md` | Technical details & architecture | 15 min |
| `LOGIN_REGISTER_TESTING_GUIDE.md` | API reference & curl examples | 15 min |

---

## 🔧 Key Files

**Backend:**
- `backend/index.php` - API entry point
- `backend/controllers/AuthController.php` - Register/login logic
- `backend/config/database.php` - Database connection
- `backend/config/response.php` - Response helpers

**Frontend:**
- `lib/pages/login_page.dart` - Login UI
- `lib/pages/register_page.dart` - Register UI  
- `lib/services/api_service.dart` - HTTP client
- `lib/providers/auth_provider.dart` - Auth state

**Database:**
- `database/cashnote.sql` - Schema & test data

---

## ❌ Troubleshooting

| Issue | Solution |
|-------|----------|
| "Connection refused" | Check PHP server running at terminal 2 |
| "404 Bad Response" | Verify baseUrl is `http://10.0.2.2:8000` in api_service.dart |
| "Database connection failed" | Run SQL setup commands, verify MySQL running |
| "Email already registered" | Use different email for test |
| "Invalid credentials" | Password is `password123` for dummy users |

---

## 🎊 Expected Result

After testing:
- ✅ New users can register successfully
- ✅ Registered users can login
- ✅ User data persists to database
- ✅ App shows user greeting on dashboard
- ✅ Passwords securely hashed with bcrypt
- ✅ Error messages display on failures

---

**Next Steps After Login/Register Works:**
1. Test cashflow features (add/edit/delete)
2. Add dashboard statistics
3. Implement logout functionality
4. Add more validation & security

---

**Status**: 🟢 READY TO TEST  
**Start With**: `QUICK_START.md`
