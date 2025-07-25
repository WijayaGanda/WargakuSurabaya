# Update Layout OPD Fields

## Perubahan Yang Dilakukan

### 1. Posisi Section OPD
- ✅ **Dipindahkan ke atas**: Section "Data Warga dan Pengaduan" sekarang muncul di paling atas form, sebelum field kategori keluhan
- ✅ **Header diperbaiki**: Mengubah judul dari "Informasi Tambahan OPD" menjadi "Data Warga dan Pengaduan" 
- ✅ **Visual enhancement**: Container header menggunakan full width (`width: double.infinity`)

### 2. Field Tambahan OPD
Sesuai dengan screenshot, menambahkan 3 field baru:

#### **Tanggal Pengaduan*** (Required)
- Input: Date field dengan format DD-MM-YYYY
- Icon: Calendar
- Default value: Tanggal hari ini
- Validation: Wajib diisi

#### **Nama Warga*** (Required)
- Input: Text field 
- Icon: Person
- Placeholder: "Masukkan nama warga"
- Validation: Wajib diisi

#### **No Telepon*** (Required)
- Input: Phone number field
- Icon: Phone
- Keyboard: Number input
- Placeholder: "Masukkan nomor telepon"
- Validation: Wajib diisi

### 3. Layout Responsif
**Row 1**: Tanggal Pengaduan + Channel
**Row 2**: Nama Warga + Jenis Kelamin  
**Row 3**: No Telepon + Social Media

✅ **Fixed overflow issue**: Setiap field menggunakan `Expanded` widget dengan spacing yang tepat
✅ **Consistent styling**: Semua field menggunakan styling yang sama dengan proper padding dan border radius
✅ **Icon integration**: Setiap field memiliki icon yang relevan

### 4. Provider Updates

#### New Fields Added:
```dart
// OPD-specific fields
String? _tanggalPengaduan;
String? _namaWarga;
String? _noTelepon;
```

#### New Getters:
```dart
String? get tanggalPengaduan => _tanggalPengaduan;
String? get namaWarga => _namaWarga;
String? get noTelepon => _noTelepon;
```

#### New Setter Methods:
```dart
void setTanggalPengaduan(String? tanggalPengaduan);
void setNamaWarga(String? namaWarga);
void setNoTelepon(String? noTelepon);
```

### 5. Enhanced Validation

```dart
// Validasi tambahan untuk OPD
if (authProvider.isAdmin()) {
  final selectedChannel = pengaduanProvider.selectedChannel;
  final selectedJenisKelamin = pengaduanProvider.selectedJenisKelamin;
  final tanggalPengaduan = pengaduanProvider.tanggalPengaduan;
  final namaWarga = pengaduanProvider.namaWarga;
  final noTelepon = pengaduanProvider.noTelepon;

  if (selectedChannel == null || 
      selectedJenisKelamin == null || selectedJenisKelamin.isEmpty ||
      tanggalPengaduan == null || tanggalPengaduan.trim().isEmpty ||
      namaWarga == null || namaWarga.trim().isEmpty ||
      noTelepon == null || noTelepon.trim().isEmpty) {
    // Show error message
    return;
  }
}
```

### 6. Reset Logic Updated
Semua field OPD baru juga di-reset saat `resetSelections()` dipanggil:
```dart
// Reset OPD-specific fields
_selectedChannel = null;
_selectedJenisKelamin = null;
_socialMedia = null;
_tanggalPengaduan = null;
_namaWarga = null;
_noTelepon = null;
```

## Result Layout Structure

### For OPD Users:
```
📋 Data Warga dan Pengaduan
├── Row 1: [Tanggal Pengaduan*] [Channel*]
├── Row 2: [Nama Warga*] [Jenis Kelamin*]  
└── Row 3: [No Telepon*] [Social Media]

📝 Standard Form Fields
├── Kategori Keluhan*
├── Topik Keluhan*
├── Jenis Topik (auto)
├── Instansi Terkait*
├── Isi Pengaduan*
├── Lokasi & Map
├── Kecamatan* & Kelurahan*
└── Photo Upload
```

### For Regular Users (Warga):
```
📝 Standard Form Fields Only
├── Kategori Keluhan*
├── Topik Keluhan*
├── Jenis Topik (auto)
├── Instansi Terkait*
├── Isi Pengaduan*
├── Lokasi & Map
├── Kecamatan* & Kelurahan*
└── Photo Upload
```

## Features Delivered

✅ **Section OPD di posisi paling atas**  
✅ **6 field lengkap sesuai screenshot**: Tanggal Pengaduan, Channel, Nama Warga, Jenis Kelamin, No Telepon, Social Media  
✅ **Layout responsif tanpa overflow**  
✅ **Validation rules untuk semua field required**  
✅ **Icon dan styling konsisten**  
✅ **State management terintegrasi dengan Provider**  
✅ **Form submission validation enhanced**  

## User Experience

- **OPD Users**: Melihat section "Data Warga dan Pengaduan" di atas dengan 6 field yang diperlukan
- **Regular Users**: Tidak melihat section OPD sama sekali, langsung ke form standard
- **No Overflow**: Layout responsive dengan proper spacing di semua device sizes
- **Clear Visual Hierarchy**: Section OPD memiliki visual distinction dengan blue accent container
