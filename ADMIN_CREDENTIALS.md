# Admin Credentials

## Dummy Admin Login

Untuk testing halaman admin, gunakan salah satu credentials berikut:

**Username:** `admin`  
**Email:** `admin@wargaku.com`  
**Password:** `Admin@123456`

> **Catatan:** Anda dapat login menggunakan username `admin` atau email `admin@wargaku.com` dengan password yang sama.

## Admin System Architecture

### Folder Structure
```
lib/admin/
├── providers/
│   ├── admin_auth_provider.dart     # Admin authentication logic
│   └── pengaduan_admin_provider.dart
├── services/
│   ├── admin_service.dart           # Admin credentials & operations
│   └── admin_api_service.dart
├── screens/
│   ├── admin_dashboard_screen.dart
│   ├── admin_riwayat_pengaduan_screen.dart
│   └── admin_detail_pengaduan_screen.dart
└── widgets/
    ├── admin_header.dart
    ├── admin_stats_card.dart
    └── admin_pengaduan_card.dart
```

### Authentication Flow
1. **Login Detection**: Sistem otomatis detect username `admin`
2. **Admin Provider**: Menggunakan `AdminAuthProvider` terpisah dari user auth
3. **Session Management**: Admin session tersimpan di storage terpisah
4. **Role-based Navigation**: Auto redirect ke Admin Dashboard

## User Role

- **Admin Role:** `admin` (handled by AdminAuthProvider)
- **User Role:** `user` (handled by AuthProvider)

## Fitur Admin

Setelah login sebagai admin, Anda akan diarahkan ke Admin Dashboard yang memiliki fitur:

1. **Dashboard Admin**
   - Statistik pengaduan (Total: 5, Pending: 2, Diproses: 1, Selesai: 1)
   - Navigasi cepat ke riwayat pengaduan
   - Quick stats cards dengan filter

2. **Riwayat Pengaduan**
   - Menampilkan semua pengaduan warga dengan dummy data
   - Filter berdasarkan status (Semua, Pending, Proses, Selesai, Ditolak)
   - Card view dengan informasi lengkap

3. **Detail Pengaduan**
   - Informasi lengkap pengaduan warga
   - Form update status pengaduan
   - Field catatan admin
   - Functional update system

4. **Admin Operations**
   - Secure logout functionality
   - Session management
   - Token validation

## Technical Implementation

### Admin Authentication
- **Provider**: `AdminAuthProvider` (terpisah dari user auth)
- **Service**: `AdminService` untuk credential validation
- **Storage**: Menggunakan `StorageService` untuk session persistence

### Security Features
- Token-based authentication
- Session validation
- Separate admin context
- Secure logout process

## Dummy Data

Sistem dilengkapi dengan 5 dummy pengaduan untuk testing:

1. **Jalan Rusak** (Pending) - Infrastruktur
2. **Lampu Jalan Mati** (Proses) - Listrik  
3. **Sampah Menumpuk** (Selesai) - Kebersihan
4. **Drainase Tersumbat** (Pending) - Infrastruktur
5. **Pohon Tumbang** (Ditolak) - Lingkungan

## Development Notes

### For Production:
- Ganti dummy credentials dengan sistem yang aman
- Implementasikan proper password hashing
- Tambahkan 2FA jika diperlukan
- Gunakan environment variables untuk credentials
- Implementasikan proper API endpoints

### For Testing:
- Credentials sudah ready untuk testing
- Dummy data tersedia untuk demo
- Admin session persistent
- Logout functionality working

## Quick Start

1. Jalankan aplikasi
2. Di halaman login, masukkan:
   - Username: `admin` ATAU Email: `admin@wargaku.com`
   - Password: `Admin@123456`
3. Sistem akan otomatis detect sebagai admin
4. Redirect ke Admin Dashboard
5. Explore fitur admin yang tersedia

---

**Admin system siap untuk development dan testing!** 🚀
