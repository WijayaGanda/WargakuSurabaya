# Assets Guide

## Logo Requirements

### Splash Screen Logo
Letakkan logo untuk splash screen di `assets/images/` dengan nama:
- `logo.png` - Logo utama (512x512px atau lebih besar)
- `logo_white.png` - Logo versi putih untuk background gelap
- `logo_transparent.png` - Logo dengan background transparan

### Format yang Disarankan
- **Format**: PNG dengan background transparan
- **Ukuran**: Minimal 512x512px (untuk kualitas terbaik)
- **Rasio**: 1:1 (persegi) atau sesuai desain logo

### Icon App
Untuk icon aplikasi, letakkan di `assets/icons/`:
- `app_icon.png` - Icon aplikasi (1024x1024px)

## Cara Menambahkan Logo

1. Siapkan file logo dalam format PNG
2. Copy file ke folder `assets/images/`
3. Beri nama sesuai konvensi di atas
4. Jalankan `flutter pub get` untuk reload assets
5. Logo akan otomatis muncul di splash screen

## Contoh Struktur File

```
assets/
├── images/
│   ├── logo.png
│   ├── logo_white.png
│   └── logo_transparent.png
└── icons/
    └── app_icon.png
```
