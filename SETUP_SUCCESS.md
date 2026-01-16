# 🔧 SETUP SELESAI - CashNote API Working!

## ✅ Status Backend
- Backend files: **COPIED** ke `C:\laragon\www\cashnote_api\`
- Apache: **RUNNING**
- MySQL: **RUNNING**
- Database: **cashnote** created
- API Routes: **ALL WORKING**
- Login Test: **✅ SUCCESS**

## 📝 Konfigurasi Database
**Database:** cashnote
**Users Dummy:**
- Email: john@example.com | Password: password | ID: 1
- Email: jane@example.com | Password: password | ID: 2

## 🚀 API Endpoints (Testing URLs)
```
Login:  curl -X POST http://localhost/cashnote_api/api.php/auth/login \
         -H "Content-Type: application/json" \
         -d "{\"email\":\"john@example.com\",\"password\":\"password\"}"

Register: curl -X POST http://localhost/cashnote_api/api.php/auth/register \
          -H "Content-Type: application/json" \
          -d "{\"name\":\"Test\",\"email\":\"test@example.com\",\"password\":\"password\"}"
```

## 📱 Untuk Flutter App (Android Emulator)
Base URL: `http://10.0.2.2/cashnote_api` ✅ (Sudah dikonfigurasi)

## ⚡ Cara Restart Flutter App
1. Di terminal Flutter yang running, ketik: `R` (Hot Restart)
2. Atau jalankan ulang: `flutter run`

## 🧹 Cleanup (Opsional)
- test.php - untuk debug input (bisa dihapus)
- users.php - untuk list users (bisa dihapus)
- hash_password.php - untuk generate hash (bisa dihapus)
- update_password.php - untuk update password (bisa dihapus)

## 📊 Testing Tools di Backend
- `/users.php` - Lihat semua users
- `/hash_password.php` - Generate password hash
- `/update_password.php` - Update password users
- `/test.php` - Debug JSON input
