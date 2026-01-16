# 🎯 TESTING CHECKLIST - LOGIN & REGISTER

**Focus**: Login dan Register authentication  
**Target**: Android Studio Emulator connecting to PHP Backend + MySQL  
**Time Estimate**: 30-45 minutes total  

---

## ✅ PRE-FLIGHT CHECKLIST

Before starting, verify you have:

- [ ] MySQL Server installed & running
- [ ] PHP 7.4+ installed (in PATH or XAMPP)
- [ ] Flutter SDK installed
- [ ] Android Studio with Emulator ready
- [ ] VS Code or IDE for editing files
- [ ] curl installed (or PowerShell will do)
- [ ] Internet connection (not required, but terminal access)

---

## 📋 DETAILED TESTING STEPS

### STEP 1: Database Setup (One Time Only) ⏱️ 5 minutes

**Goal**: Create database schema with test data

**Actions**:

1. Open Command Prompt or PowerShell
2. Navigate to MySQL folder:
   ```powershell
   cd C:\xampp\mysql\bin
   ```
   OR if MySQL in PATH:
   ```powershell
   mysql -u root
   ```

3. You should see MySQL prompt: `mysql>`

4. Copy & Paste this entire SQL block:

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

5. Press Enter to execute

6. **Expected Output**:
```
mysql> USE cashnote;
Database changed

mysql> CREATE TABLE...
Query OK, 0 rows affected

mysql> INSERT INTO users...
Query OK, 2 rows affected

mysql> SELECT * FROM users;
+----+-----------+------------------+----------------------------------+---------------------+
| id | name      | email            | password                         | created_at          |
+----+-----------+------------------+----------------------------------+---------------------+
|  1 | John Doe  | john@example.com | $2y$10$n9qo8uLOickgx2ZMRZoMyeI... | 2026-01-16 10:00:00 |
|  2 | Jane Smith| jane@example.com | $2y$10$n9qo8uLOickgx2ZMRZoMyeI... | 2026-01-16 10:00:00 |
+----+-----------+------------------+----------------------------------+---------------------+
2 rows in set
```

**✅ SUCCESS**: Database ready!  
**Exit MySQL**: Type `exit` or `quit`

---

### STEP 2: Start PHP Backend Server ⏱️ 1 minute

**Goal**: Run PHP built-in server at localhost:8000

**Actions**:

1. Open NEW Terminal/PowerShell window
2. Navigate to backend folder:
   ```powershell
   cd "c:\KULIAH\TUGAS FLUTTER\tugasflutter\backend"
   ```

3. Start PHP server:
   ```powershell
   php -S localhost:8000
   ```

4. **Expected Output**:
```
[Wed Jan 16 10:30:00 2026] Development Server (http://127.0.0.1:8000)
[Wed Jan 16 10:30:00 2026] Listening on http://127.0.0.1:8000
Press Ctrl+C to quit.
```

**✅ SUCCESS**: PHP server running!  
**⚠️ IMPORTANT**: Keep this terminal OPEN throughout testing!

---

### STEP 3: Test API with CURL ⏱️ 10 minutes

**Goal**: Verify backend API responds correctly

**Actions**:

1. Open ANOTHER NEW Terminal/PowerShell window (3rd terminal!)
2. Go to project root (any directory is fine for curl)

3. **Test 3.1: Check API Status**
   ```powershell
   curl http://localhost:8000/
   ```
   Expected: JSON response with endpoints list
   Status: `"status": true`

4. **Test 3.2: Register New User (Valid)**
   ```powershell
   curl -X POST http://localhost:8000/auth/register `
     -H "Content-Type: application/json" `
     -d '{"name":"Curl Test User","email":"curl@example.com","password":"password123"}'
   ```
   Expected Response:
   ```json
   {
     "status": true,
     "message": "Registration successful",
     "data": {
       "user_id": 3,
       "name": "Curl Test User",
       "email": "curl@example.com"
     }
   }
   ```
   Status Code: **201 Created** ✅

5. **Test 3.3: Register Duplicate Email (Should Fail)**
   ```powershell
   curl -X POST http://localhost:8000/auth/register `
     -H "Content-Type: application/json" `
     -d '{"name":"Another User","email":"john@example.com","password":"password123"}'
   ```
   Expected Response:
   ```json
   {
     "status": false,
     "message": "Email already registered",
     "data": null
   }
   ```
   Status Code: **400 Bad Request** ✅

6. **Test 3.4: Register with Invalid Email (Should Fail)**
   ```powershell
   curl -X POST http://localhost:8000/auth/register `
     -H "Content-Type: application/json" `
     -d '{"name":"Bad Email","email":"notanemail","password":"password123"}'
   ```
   Expected Response:
   ```json
   {
     "status": false,
     "message": "Validation error",
     "errors": {
       "email": "Valid email is required"
     }
   }
   ```
   Status Code: **422 Unprocessable Entity** ✅

7. **Test 3.5: Register with Short Password (Should Fail)**
   ```powershell
   curl -X POST http://localhost:8000/auth/register `
     -H "Content-Type: application/json" `
     -d '{"name":"Short Password","email":"shortpass@example.com","password":"123"}'
   ```
   Expected Response:
   ```json
   {
     "status": false,
     "message": "Validation error",
     "errors": {
       "password": "Password must be at least 6 characters"
     }
   }
   ```
   Status Code: **422 Unprocessable Entity** ✅

8. **Test 3.6: Login Valid Credentials**
   ```powershell
   curl -X POST http://localhost:8000/auth/login `
     -H "Content-Type: application/json" `
     -d '{"email":"john@example.com","password":"password123"}'
   ```
   Expected Response:
   ```json
   {
     "status": true,
     "message": "Login successful",
     "data": {
       "user_id": 1,
       "name": "John Doe",
       "email": "john@example.com",
       "token": "1|1737<timestamp>|<hash>"
     }
   }
   ```
   Status Code: **200 OK** ✅

9. **Test 3.7: Login Wrong Password (Should Fail)**
   ```powershell
   curl -X POST http://localhost:8000/auth/login `
     -H "Content-Type: application/json" `
     -d '{"email":"john@example.com","password":"wrongpassword"}'
   ```
   Expected Response:
   ```json
   {
     "status": false,
     "message": "Invalid email or password",
     "data": null
   }
   ```
   Status Code: **401 Unauthorized** ✅

10. **Test 3.8: Login Email Not Found (Should Fail)**
    ```powershell
    curl -X POST http://localhost:8000/auth/login `
      -H "Content-Type: application/json" `
      -d '{"email":"notfound@example.com","password":"password123"}'
    ```
    Expected Response:
    ```json
    {
      "status": false,
      "message": "Invalid email or password",
      "data": null
    }
    ```
    Status Code: **401 Unauthorized** ✅

**✅ CURL TESTING COMPLETE**: All API endpoints responding correctly!

---

### STEP 4: Test Flutter App - Register ⏱️ 5 minutes

**Goal**: Register new user from Flutter app

**Actions**:

1. Open ANOTHER NEW Terminal/PowerShell window (4th terminal!)
   ```powershell
   cd "c:\KULIAH\TUGAS FLUTTER\tugasflutter"
   ```

2. Start Flutter app:
   ```powershell
   flutter run -d emulator-5554
   ```

3. Wait for app to build and launch on emulator (2-3 minutes)

4. **Expected**: App shows LoginPage with login form

5. Click "Register" or "Daftar" button

6. **Expected**: Navigate to RegisterPage with form:
   - Name input field
   - Email input field  
   - Password input field
   - Confirm Password input field
   - Register button

7. Fill form with test data:
   ```
   Name: Flutter Test User
   Email: flutter@example.com
   Password: flutter123
   Confirm Password: flutter123
   ```

8. Click "Register" button

9. **Expected Success Response**:
   - ✅ Green SnackBar: "Registration successful"
   - ✅ Auto-redirect to DashboardPage
   - ✅ User greeting shows: "Halo, Flutter Test User"
   - ✅ Console shows: `POST http://10.0.2.2:8000/auth/register` → Status 201

10. **Check Console Output** (Flutter console should show):
    ```
    📤 REQUEST: POST http://10.0.2.2:8000/auth/register
    Method: POST
    Headers: {content-type: application/json}
    Body: {"name":"Flutter Test User","email":"flutter@example.com","password":"flutter123"}
    
    📥 RESPONSE: 201 Created
    Body: {"status":true,"message":"Registration successful","data":{...}}
    ```

**✅ REGISTER TEST COMPLETE**: New user registered successfully!

---

### STEP 5: Test Flutter App - Login ⏱️ 5 minutes

**Goal**: Login with registered user

**Actions**:

1. In same Flutter app, click "Logout" button (if visible)
   OR restart app: `flutter run -d emulator-5554`

2. **Expected**: Navigate to LoginPage with login form:
   - Email input field
   - Password input field
   - Login button
   - Register button

3. Fill form with credentials from Step 4:
   ```
   Email: flutter@example.com
   Password: flutter123
   ```

4. Click "Login" button

5. **Expected Success Response**:
   - ✅ Green SnackBar: "Login successful"
   - ✅ Auto-redirect to DashboardPage
   - ✅ User greeting shows: "Halo, Flutter Test User"
   - ✅ Console shows: `POST http://10.0.2.2:8000/auth/login` → Status 200

6. **Check Console Output** (Flutter console should show):
   ```
   📤 REQUEST: POST http://10.0.2.2:8000/auth/login
   Method: POST
   Headers: {content-type: application/json}
   Body: {"email":"flutter@example.com","password":"flutter123"}
   
   📥 RESPONSE: 200 OK
   Body: {"status":true,"message":"Login successful","data":{...}}
   ```

7. **Test Wrong Password**:
   - Logout or restart
   - Try login with same email but wrong password
   - **Expected**: Red SnackBar: "Invalid email or password"
   - Stay on LoginPage

**✅ LOGIN TEST COMPLETE**: User login working correctly!

---

### STEP 6: Verify Database ⏱️ 3 minutes

**Goal**: Confirm new users persisted to database

**Actions**:

1. Go back to MySQL Terminal (from Step 1)
2. If closed, reopen MySQL:
   ```powershell
   cd C:\xampp\mysql\bin
   mysql -u root -e "USE cashnote; SELECT id, name, email, created_at FROM users ORDER BY id DESC;"
   ```

3. **Expected Output**:
   ```
   +----+-------------------+----------------------+---------------------+
   | id | name              | email                | created_at          |
   +----+-------------------+----------------------+---------------------+
   |  4 | Flutter Test User | flutter@example.com  | 2026-01-16 15:45:00 |
   |  3 | Curl Test User    | curl@example.com     | 2026-01-16 15:30:00 |
   |  2 | Jane Smith        | jane@example.com     | 2026-01-16 10:00:00 |
   |  1 | John Doe          | john@example.com     | 2026-01-16 10:00:00 |
   +----+-------------------+----------------------+---------------------+
   ```

4. **Verify Password Hashing**:
   ```sql
   USE cashnote;
   SELECT email, password FROM users WHERE email = 'flutter@example.com';
   ```

5. **Expected Output**:
   ```
   +----------------------+----------------------------------+
   | email                | password                         |
   +----------------------+----------------------------------+
   | flutter@example.com  | $2y$10$n9qo8uLOickgx2ZMRZoMyeI... |
   +----------------------+----------------------------------+
   ```

   **✅ Password is bcrypt hashed (starts with $2y$10$), NOT plain text!**

**✅ DATABASE VERIFICATION COMPLETE**: Data persisted correctly!

---

## ✅ FINAL SUCCESS CHECKLIST

Mark these as you complete each test:

**Database & Backend:**
- [ ] MySQL database `cashnote` created
- [ ] `users` table created with correct schema
- [ ] Test users inserted (john, jane)
- [ ] PHP server running at localhost:8000
- [ ] API status endpoint returns 200 OK

**API Validation Tests:**
- [ ] Register valid user returns 201 Created
- [ ] Register duplicate email returns 400
- [ ] Register invalid email returns 422
- [ ] Register short password returns 422
- [ ] Login valid credentials returns 200 OK with token
- [ ] Login wrong password returns 401
- [ ] Login email not found returns 401

**Flutter App Tests:**
- [ ] App starts without errors
- [ ] LoginPage displays correctly
- [ ] RegisterPage accessible from LoginPage
- [ ] Register form validates inputs
- [ ] Register button sends HTTP POST
- [ ] Register success redirects to Dashboard
- [ ] Register failure shows error message
- [ ] Login form validates inputs
- [ ] Login button sends HTTP POST
- [ ] Login success redirects to Dashboard
- [ ] Login failure shows error message
- [ ] User greeting displays correct name
- [ ] Console shows HTTP requests/responses

**Database Verification:**
- [ ] New users appear in database after registration
- [ ] Passwords are bcrypt hashed (not plain text)
- [ ] User timestamps are correct
- [ ] Email uniqueness enforced (no duplicates)

**Count**: If ALL 40+ items checked ✅ → **TESTING COMPLETE!**

---

## 📊 Test Results Summary

| Test Case | Status | Evidence |
|-----------|--------|----------|
| API Status | ✅ | HTTP 200, endpoints listed |
| Register Valid | ✅ | HTTP 201, user_id returned |
| Register Duplicate | ✅ | HTTP 400, email exists message |
| Register Invalid Email | ✅ | HTTP 422, validation error |
| Register Short Password | ✅ | HTTP 422, validation error |
| Login Valid | ✅ | HTTP 200, token generated |
| Login Invalid | ✅ | HTTP 401, error message |
| Flutter Register | ✅ | Success SnackBar, Dashboard redirect |
| Flutter Login | ✅ | Success SnackBar, Dashboard redirect |
| Database Persisted | ✅ | New users in DB, bcrypt hashed |

---

## 🎊 SUCCESS!

If you've completed all 6 steps and checked all boxes:

✅ **Login & Register is FULLY WORKING!**

**Now you can:**
- ✅ Register new users via Flutter app
- ✅ Login with registered credentials  
- ✅ User data persists to database
- ✅ Passwords are securely hashed
- ✅ Error handling works correctly

**Next Phase**: Implement CashFlow features (add/edit/delete cashflows)

---

## 📞 Need Help?

**If curl tests fail:**
1. Check PHP server terminal - is it still running?
2. Try: `curl http://localhost:8000/`
3. Should show API status (if working)

**If Flutter app fails:**
1. Check Flutter console for HTTP errors
2. Verify baseUrl is `http://10.0.2.2:8000`
3. Make sure PHP server running

**If database issues:**
1. Verify MySQL running
2. Run STEP 1 SQL commands again
3. Check database.php credentials

**Still stuck?**
- Read TESTING_GUIDE_DETAILED.md for troubleshooting
- Check IMPLEMENTATION_SUMMARY.md for technical details

---

**Test Date**: 2026-01-16
**Tester**: [Your Name]
**Status**: 🟢 READY TO BEGIN

**Let's Start: Begin with STEP 1!**
