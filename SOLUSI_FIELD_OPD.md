# Solusi Field Tambahan OPD pada Halaman Pengaduan

## Problem Statement
Ketika login sebagai OPD dan melakukan pengaduan, diperlukan field tambahan seperti:
- **Channel** (dropdown dari API https://api-mc.surabaya.go.id/api/mediacenter/channel)
- **Jenis Kelamin** (dropdown Laki-laki/Perempuan)  
- **Social Media** (input text field)

Solusi yang diperlukan adalah conditional rendering berdasarkan role user tanpa membuat halaman terpisah.

## Solusi Implementasi

### 1. Model untuk Channel
Membuat `ChannelModel` di `lib/models/channel_model.dart`:
```dart
class ChannelModel {
  final int id;
  final String name;
  
  // Constructor, fromJson, toJson, equality operators
}
```

### 2. Update PengaduanProvider
Menambahkan field OPD di `lib/providers/pengaduan_provider.dart`:

#### Field Tambahan:
```dart
// OPD-specific fields
ChannelModel? _selectedChannel;
String? _selectedJenisKelamin;
String? _socialMedia;
List<ChannelModel> _channelList = [];
bool _isLoadingChannel = false;
```

#### Method Tambahan:
```dart
// Fetch channel list
Future<void> fetchChannel() async {
  _channelList = await _apiService.getChannelList();
}

// Selector methods
void selectChannel(ChannelModel? channel);
void selectJenisKelamin(String? jenisKelamin);
void setSocialMedia(String? socialMedia);

// Updated initialize method
Future<void> initializeDataWithOPD(String tokenMedcen, String bearerToken, {bool isOPD = false}) async {
  await Future.wait([
    fetchKategori(tokenMedcen),
    fetchKecamatan(bearerToken),
    if (isOPD) fetchChannel(), // Only fetch channel if user is OPD
  ]);
}
```

### 3. Update ApiService  
Menambahkan method `getChannelList()` di `lib/services/api_service.dart`:
```dart
Future<List<ChannelModel>> getChannelList() async {
  const String url = 'https://api-mc.surabaya.go.id/api/mediacenter/channel';
  
  final response = await http.get(Uri.parse(url), headers: _headers);
  
  if (response.statusCode == 200) {
    final dynamic data = json.decode(response.body);
    
    if (data is Map && data['status'] == true && data['result'] is List) {
      final List<dynamic> dataList = data['result'];
      // Filter out "Pilih Channel" option (id: 0)
      final filteredList = dataList.where((item) => item['id'] != 0).toList();
      return filteredList.map((json) => ChannelModel.fromJson(json)).toList();
    }
  }
  
  throw Exception('Failed to load channel: ${response.statusCode}');
}
```

### 4. Update PengaduanScreen
Modifikasi `lib/screens/pengaduan_screen.dart`:

#### Conditional Rendering:
```dart
// OPD-specific fields (only show if user is OPD)
Consumer<AuthProvider>(
  builder: (context, authProvider, child) {
    if (!authProvider.isAdmin()) {
      return const SizedBox.shrink(); // Hide if not OPD
    }
    
    return Column(
      children: [
        _buildOPDFields(),
        const SizedBox(height: 20),
      ],
    );
  },
),
```

#### Method _buildOPDFields():
```dart
Widget _buildOPDFields() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Header section with icon
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(Icons.admin_panel_settings, color: Colors.blue),
            SizedBox(width: 8),
            Text('Informasi Tambahan OPD', 
                 style: TextStyle(fontWeight: FontWeight.w600, color: Colors.blue)),
          ],
        ),
      ),
      
      // Channel dropdown
      Consumer<PengaduanProvider>(
        builder: (context, provider, child) {
          return _buildSearchableDropdown<ChannelModel>(
            label: 'Channel *',
            hint: 'Pilih Channel',
            items: provider.channelList,
            selectedValue: provider.selectedChannel,
            onChanged: (value) => provider.selectChannel(value),
            displayText: (item) => item.name,
            isLoading: provider.isLoadingChannel,
          );
        },
      ),
      
      // Row for Jenis Kelamin and Social Media
      Row(
        children: [
          // Jenis Kelamin dropdown
          Expanded(
            child: DropdownButtonFormField<String>(
              value: provider.selectedJenisKelamin,
              items: ['Laki-laki', 'Perempuan'].map((jenisKelamin) => 
                DropdownMenuItem(value: jenisKelamin, child: Text(jenisKelamin))
              ).toList(),
              onChanged: (value) => provider.selectJenisKelamin(value),
              validator: (value) => value == null ? 'Jenis kelamin harus dipilih' : null,
            ),
          ),
          
          // Social Media input
          Expanded(
            child: TextFormField(
              initialValue: provider.socialMedia,
              onChanged: (value) => provider.setSocialMedia(value),
              decoration: InputDecoration(hintText: 'Masukkan akun social media'),
            ),
          ),
        ],
      ),
    ],
  );
}
```

#### Updated Initialization:
```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final pengaduanProvider = context.read<PengaduanProvider>();
    final authProvider = context.read<AuthProvider>();

    if (authProvider.tokenMedcen != null && authProvider.token != null) {
      // Check if user is OPD and pass the flag
      final isOPD = authProvider.isAdmin();
      pengaduanProvider.initializeDataWithOPD(
          authProvider.tokenMedcen!, authProvider.token!, isOPD: isOPD);
    }
  });
}
```

#### Enhanced Validation:
```dart
Future<void> _submitForm() async {
  // ... existing validation ...
  
  // Additional validation for OPD fields
  if (authProvider.isAdmin()) {
    final selectedChannel = pengaduanProvider.selectedChannel;
    final selectedJenisKelamin = pengaduanProvider.selectedJenisKelamin;

    if (selectedChannel == null || selectedJenisKelamin == null || selectedJenisKelamin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap lengkapi semua field OPD yang wajib diisi.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
  }
  
  // ... rest of submission logic ...
}
```

## Keuntungan Solusi Ini

### 1. **Single Page Solution**
- Tidak perlu membuat halaman terpisah
- Conditional rendering berdasarkan role user
- UI yang konsisten untuk semua user

### 2. **Role-Based Field Display**
- Field OPD hanya muncul jika `authProvider.isAdmin()` return `true`
- Warga biasa tidak akan melihat field tambahan
- Automatic hide/show tanpa manual configuration

### 3. **Validation Intelligence**
- Validation field OPD hanya dijalankan jika user adalah OPD
- Warga biasa tidak terkena constraint validation OPD
- Error messages yang spesifik untuk setiap role

### 4. **Performance Optimized**
- Channel list hanya di-fetch jika user adalah OPD (`isOPD: true`)
- Tidak ada waste API calls untuk warga biasa
- Lazy loading untuk resource yang tidak diperlukan

### 5. **Maintainable Architecture**
- Clean separation antara logic OPD dan warga
- Provider pattern untuk state management
- Reusable components (_buildSearchableDropdown)

## API Integration

### Channel API Response
```json
{
  "status": true,
  "result": [
    {"id": 0, "name": "Pilih Channel"},
    {"id": 1, "name": "Website"},
    {"id": 8, "name": "Facebook"},
    {"id": 9, "name": "Twitter"},
    {"id": 12, "name": "Instagram"},
    {"id": 20, "name": "Whatsapp"}
  ]
}
```

### Filtering Logic
- Filter out `id: 0` (Pilih Channel) option
- Map to `ChannelModel` objects
- Handle error cases gracefully

## User Experience

### For Regular Citizens (Warga):
- Standard form dengan field biasa
- Tidak ada confusion dengan field yang tidak relevant
- Simple dan straightforward submission process

### For OPD Users:
- Additional fields muncul otomatis setelah login
- Clear visual indication dengan header "Informasi Tambahan OPD"  
- Blue accent color untuk membedakan section OPD
- Mandatory field validation untuk Channel dan Jenis Kelamin
- Optional Social Media field

## Implementation Notes

1. **Role Detection**: Menggunakan `authProvider.isAdmin()` untuk detect OPD role
2. **State Management**: PengaduanProvider handle semua state untuk OPD fields
3. **Validation**: Form validation enhanced untuk include OPD-specific rules
4. **Error Handling**: Graceful error handling untuk API channel failures
5. **Performance**: Conditional API calls berdasarkan user role

Solusi ini memberikan flexibility untuk handle different user types dalam satu halaman tanpa code duplication atau complexity yang berlebihan.
