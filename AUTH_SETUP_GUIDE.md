# Setup dan Testing Login/Register

## 1. Setup Database

### Langkah 1: Buka phpMyAdmin atau MySQL Client
- Akses http://localhost/phpmyadmin (jika menggunakan XAMPP)
- Atau gunakan MySQL command line

### Langkah 2: Jalankan SQL Script
Salin dan jalankan query di file `database/cashnote.sql` untuk membuat database dan tables.

Atau jalankan command di terminal:
```
mysql -u root -p < database/cashnote.sql
```

### Langkah 3: Verifikasi Database
```sql
USE cashnote;
SHOW TABLES;
SELECT * FROM users;
```

## 2. Setup Backend API

### Langkah 1: Pastikan Apache/PHP Server Running
- XAMPP: Start Apache dan MySQL
- Atau gunakan PHP Built-in Server:
```
php -S localhost:8000 -t backend/
```

### Langkah 2: Verifikasi API Endpoint
Test dengan curl atau Postman:

**Register:**
```bash
curl -X POST http://localhost/cashnote_api/api.php/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test User",
    "email": "test@example.com",
    "password": "password123"
  }'
```

**Login:**
```bash
curl -X POST http://localhost/cashnote_api/api.php/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

## 3. Setup Flutter App

### Langkah 1: Update API Base URL (jika diperlukan)
Edit `lib/services/api_service.dart`:
```dart
static const String baseUrl = "http://10.0.2.2/cashnote_api";
```

**Catatan:**
- `10.0.2.2` adalah default host untuk Android Emulator (maps ke localhost)
- Untuk physical device, gunakan IP address komputer Anda
- Untuk Web, gunakan `http://localhost/cashnote_api`

### Langkah 2: Setup Emulator/Device
```bash
# List available devices
flutter devices

# Run app on emulator
flutter run -d emulator-5554
```

## 4. Testing Auth Flow

### Test Register
1. Buka aplikasi Flutter
2. Klik "Register"
3. Isi form dengan data baru:
   - Name: John Test
   - Email: johntest@example.com
   - Password: password123
   - Confirm Password: password123
4. Klik "Register"
5. Seharusnya login otomatis dan masuk ke Dashboard

### Verifikasi Database
```sql
SELECT * FROM users WHERE email = 'johntest@example.com';
```

### Test Login
1. Logout dari app
2. Klik "Login"
3. Isi email dan password user yang baru dibuat
4. Seharusnya berhasil login dan masuk ke Dashboard

## 5. Troubleshooting

### Error: Connection Refused
- Pastikan MySQL server running
- Pastikan Apache/PHP server running
- Periksa URL di api_service.dart

### Error: Database not found
- Jalankan SQL script dari cashnote.sql
- Verifikasi database dibuat dengan: `SHOW DATABASES;`

### Error: User already registered
- Email sudah terdaftar di database
- Gunakan email yang berbeda

### Error: Invalid credentials
- Email atau password salah
- Pastikan user sudah terdaftar sebelumnya

### App crash saat register
- Lihat Flutter console untuk error messages
- Pastikan backend API merespons dengan benar
- Test API dengan curl terlebih dahulu

## 6. Testing dengan Test Accounts

### Default Test Accounts (dari database seed)
```
Account 1:
Email: john@example.com
Password: password123

Account 2:
Email: jane@example.com
Password: password123
```

Password default (dari SQL script) di-hash dengan bcrypt. Untuk test, gunakan password "password123".
