# CashNote - Aplikasi Pencatat Keuangan

CashNote adalah aplikasi mobile untuk mencatat dan mengelola arus kas (cash flow) Anda dengan fitur dashboard, CRUD cash flow, dan autentikasi pengguna.

## Stack Teknologi

- **Frontend**: Flutter dengan Dart
- **Backend**: PHP Native (Procedural)
- **Database**: MySQL
- **Server**: Apache (Laragon)
- **API**: REST API dengan format JSON
- **State Management**: Provider Pattern
- **HTTP Client**: Dio
- **Local Storage**: SharedPreferences

## Fitur Aplikasi

1. **Autentikasi**
   - Register user baru
   - Login dengan email & password
   - Session management dengan token
   - Logout

2. **Dashboard**
   - Total pemasukan (income)
   - Total pengeluaran (expense)
   - Saldo otomatis (balance = income - expense)
   - Daftar transaksi terbaru

3. **CRUD Cash Flow**
   - Tambah cash flow (income/expense)
   - Lihat semua cash flow dengan filter
   - Edit cash flow
   - Hapus cash flow

## Struktur Project

```
tugasflutter/
├── backend/
│   ├── api.php                    # Entry point API
│   ├── config/
│   │   ├── cors.php              # CORS handler
│   │   ├── database.php          # Database connection
│   │   └── response.php          # API response & validation helpers
│   └── controllers/
│       ├── AuthController.php    # Register & Login
│       ├── CashFlowController.php # CRUD cash flow
│       └── DashboardController.php # Dashboard data
├── database/
│   └── cashnote.sql              # Database schema & dummy data
├── lib/
│   ├── main.dart                 # Entry point Flutter
│   ├── models/
│   │   ├── api_response.dart
│   │   ├── cash_flow.dart
│   │   └── user.dart
│   ├── pages/
│   │   ├── add_cashflow_page.dart
│   │   ├── cashflow_list_page.dart
│   │   ├── dashboard_page.dart
│   │   ├── login_page.dart
│   │   └── register_page.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   └── cashflow_provider.dart
│   └── services/
│       └── api_service.dart
└── pubspec.yaml                  # Dependencies
```

## Setup Langkah Demi Langkah

### A. Setup Database MySQL (Laragon)

#### 1. Buka Laragon
- Buka aplikasi Laragon
- Pastikan MySQL sudah running (tombol START atau QUICK START)

#### 2. Buka phpMyAdmin
- Di Laragon, klik **Database** → **phpMyAdmin**
- Atau buka browser ke `http://localhost/phpmyadmin`

#### 3. Import Database Schema
- Login ke phpMyAdmin (default: root, no password)
- Buat database baru atau impor SQL:
  - Click **New** (atau **Create**)
  - Masukkan nama: `cashnote`
  - Click **Create**
- Klik database `cashnote`
- Klik tab **Import**
- Browse file: `database/cashnote.sql`
- Klik **Import**

#### 4. Verifikasi Database
- Lihat 2 tabel: `users` dan `cash_flows`
- Lihat dummy data di kedua tabel

### B. Setup Backend PHP

#### 1. Copy File Backend ke Laragon
- Buka folder Laragon: `C:\laragon\www\` (atau sesuai instalasi Anda)
- Buat folder baru: `cashnote_api`
- Copy semua file dari folder `backend/` ke `C:\laragon\www\cashnote_api\`

Struktur folder seharusnya:
```
C:\laragon\www\cashnote_api\
├── api.php
├── config/
│   ├── cors.php
│   ├── database.php
│   └── response.php
└── controllers/
    ├── AuthController.php
    ├── CashFlowController.php
    └── DashboardController.php
```

#### 2. Pastikan Laragon Running
- Laragon harus dalam status **Running**
- Port 80 untuk Apache harus tersedia

#### 3. Test API
- Buka browser ke: `http://localhost/cashnote_api/api.php`
- Seharusnya muncul response: `{"status":false,"message":"Endpoint not found"}`

### C. Setup Flutter

#### 1. Install Dependencies
```bash
cd path/to/tugasflutter
flutter pub get
```

#### 2. Konfigurasi Base URL
- File: `lib/services/api_service.dart`
- Base URL sudah dikonfigurasi: `http://10.0.2.2/cashnote_api`
- Port 10.0.2.2 adalah localhost dari Android Emulator

#### 3. Jalankan Flutter
```bash
# Pastikan emulator/device sudah running
flutter run

# Atau untuk release build
flutter run --release
```

## Cara Menggunakan Aplikasi

### 1. Register (Pendaftaran Akun)
- Buka aplikasi
- Klik **Sign Up**
- Isi:
  - Full Name: Nama lengkap
  - Email: Email unik
  - Password: Min 6 karakter
  - Confirm Password: Sama dengan password
- Klik **Create Account**
- Redirect ke login

### 2. Login
- Masukkan email dan password
- Klik **Login**
- Berhasil login → Redirect ke Dashboard

### 3. Dashboard
- Lihat **Total Balance** (otomatis: income - expense)
- Lihat **Income** dan **Expense** totals
- Lihat **Recent Transactions** (5 transaksi terbaru)
- Klik **View All** untuk lihat semua cash flows

### 4. Tambah Cash Flow
- Klik tombol **+** (FAB) di halaman Dashboard/Cash Flow List
- Atau klik tombol **+ Add** di halaman Cash Flow
- Isi form:
  - **Type**: Pilih Income atau Expense
  - **Category**: Pilih kategori (Salary, Food, dll)
  - **Amount**: Nominal (angka saja, tanpa Rp)
  - **Date**: Tanggal transaksi (tap untuk date picker)
  - **Description**: Keterangan (opsional)
- Klik **Add**
- Notifikasi success → Kembali ke list

### 5. Edit Cash Flow
- Ke halaman Cash Flow List
- Tap icon **Edit** (pensil) pada transaksi
- Ubah data yang diperlukan
- Klik **Update**

### 6. Hapus Cash Flow
- Ke halaman Cash Flow List
- Tap icon **Delete** (tempat sampah) pada transaksi
- Confirm di dialog
- Transaksi terhapus

### 7. Filter Cash Flow
- Di Cash Flow List, gunakan tombol filter: **All**, **Income**, **Expense**
- List akan otomatis filter sesuai pilihan

### 8. Logout
- Buka Dashboard
- Klik icon **Logout** (exit) di appbar
- Confirm di dialog
- Kembali ke Login Page

## API Endpoints

### Auth Endpoints

#### Register
```
POST /auth/register
Content-Type: application/json

{
  "name": "John Doe",
  "email": "john@example.com",
  "password": "password123"
}

Response 201:
{
  "status": true,
  "message": "Registration successful",
  "data": {
    "user_id": 1,
    "name": "John Doe",
    "email": "john@example.com"
  }
}
```

#### Login
```
POST /auth/login
Content-Type: application/json

{
  "email": "john@example.com",
  "password": "password123"
}

Response 200:
{
  "status": true,
  "message": "Login successful",
  "data": {
    "user_id": 1,
    "name": "John Doe",
    "email": "john@example.com",
    "token": "1|1234567890|hash..."
  }
}
```

### Cash Flow Endpoints

#### Get All Cash Flows
```
GET /cashflow?user_id=1

Response 200:
{
  "status": true,
  "message": "Cash flows retrieved successfully",
  "data": [
    {
      "id": 1,
      "user_id": 1,
      "type": "income",
      "category": "Salary",
      "amount": "5000000",
      "description": "Monthly salary",
      "date": "2026-01-15",
      "created_at": "2026-01-16 10:00:00",
      "updated_at": "2026-01-16 10:00:00"
    }
  ]
}
```

#### Add Cash Flow
```
POST /cashflow
Content-Type: application/json

{
  "user_id": 1,
  "type": "expense",
  "category": "Food",
  "amount": 250000,
  "description": "Grocery",
  "date": "2026-01-16"
}

Response 201:
{
  "status": true,
  "message": "Cash flow added successfully",
  "data": {
    "id": 7,
    "user_id": 1,
    "type": "expense",
    "category": "Food",
    "amount": "250000",
    "description": "Grocery",
    "date": "2026-01-16"
  }
}
```

#### Update Cash Flow
```
PUT /cashflow/1
Content-Type: application/json

{
  "user_id": 1,
  "category": "Food & Drink",
  "amount": 300000
}

Response 200:
{
  "status": true,
  "message": "Cash flow updated successfully",
  "data": null
}
```

#### Delete Cash Flow
```
DELETE /cashflow/1
Content-Type: application/json

{
  "user_id": 1
}

Response 200:
{
  "status": true,
  "message": "Cash flow deleted successfully",
  "data": null
}
```

### Dashboard Endpoint

#### Get Dashboard Data
```
GET /dashboard?user_id=1

Response 200:
{
  "status": true,
  "message": "Dashboard data retrieved successfully",
  "data": {
    "total_income": 6500000,
    "total_expense": 1050000,
    "balance": 5450000,
    "recent_transactions": [
      {
        "id": 1,
        "type": "income",
        "category": "Salary",
        "amount": "5000000",
        "description": "Monthly salary",
        "date": "2026-01-15",
        "created_at": "2026-01-15 10:00:00"
      }
    ]
  }
}
```

## Troubleshooting

### 1. Error: "Connection refused"
**Penyebab**: Backend/Laragon tidak running
**Solusi**:
- Pastikan Laragon running
- Pastikan file backend di `C:\laragon\www\cashnote_api\`
- Test: Buka `http://localhost/cashnote_api/api.php` di browser

### 2. Error: "Database connection failed"
**Penyebab**: MySQL tidak running atau konfigurasi salah
**Solusi**:
- Pastikan MySQL running di Laragon
- Periksa `backend/config/database.php` - database name, user, password
- Default: host=localhost, user=root, password='', database=cashnote

### 3. Flutter Can't Connect to API
**Penyebab**: Base URL salah atau emulator belum setup
**Solusi**:
- Pastikan menggunakan base URL: `http://10.0.2.2/cashnote_api`
- 10.0.2.2 = localhost dari Android Emulator
- Jika pakai device fisik, ganti dengan IP komputer: `http://192.168.x.x/cashnote_api`

### 4. Login Fails dengan Email Sudah Ada
**Penyebab**: Email sudah terdaftar di database
**Solusi**:
- Gunakan email yang belum terdaftar
- Atau delete user dari database dan daftar ulang

### 5. Tidak Bisa Tap Button di Flutter
**Penyebab**: App sedang loading atau error
**Solusi**:
- Tunggu hingga loading selesai
- Lihat console untuk error messages
- Klik refresh untuk reload

## Contoh Data Login

Database sudah berisi 2 user dummy:

**User 1:**
- Email: john@example.com
- Password: password (password_hash: bcrypt)
- Sudah ada 6 transaksi

**User 2:**
- Email: jane@example.com
- Password: password
- Sudah ada 4 transaksi

**Note**: Password asli adalah "password" (6 karakter), sudah di-hash dengan bcrypt.

## Tips & Best Practices

1. **Security**
   - Jangan hardcode API key di code
   - Gunakan HTTPS untuk production
   - Validasi input di backend dan frontend

2. **Performance**
   - Cache data dengan SharedPreferences
   - Gunakan pagination untuk list besar
   - Implement image caching

3. **UX**
   - Tampilkan loading indicator
   - Handle error dengan user-friendly message
   - Gunakan refresh untuk sync data

4. **Development**
   - Gunakan `flutter run --verbose` untuk debug
   - Gunakan DevTools: `flutter pub global run devtools`
   - Test API dengan Postman sebelum integrate dengan Flutter

## Next Steps (Future Enhancement)

- [ ] Add photo/receipt upload
- [ ] Export to PDF/Excel
- [ ] Budget planning & alerts
- [ ] Categorized analytics & charts
- [ ] Multi-device sync
- [ ] Dark mode
- [ ] Multi-language support
- [ ] Notification reminders

## Lisensi

Open source untuk pembelajaran

## Support

Untuk pertanyaan atau issues, silakan buat issue di repository ini.
