import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/app_header.dart';

class DetailProfilScreen extends StatelessWidget {
  const DetailProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with back button
              AppHeader(
                title: 'Detail Profil',
                subtitle: 'Informasi lengkap data pengguna',
                leadingIcon: Icons.arrow_back,
                onLeadingPressed: () => Navigator.of(context).pop(),
                showBookmark: false,
              ),

              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      if (authProvider.isLoading) {
                        return const LoadingWidget(
                          message: 'Memuat data profil...',
                        );
                      }

                      if (!authProvider.isLoggedIn ||
                          authProvider.user == null) {
                        return _buildErrorView(context);
                      }

                      return _buildProfileDetail(context, authProvider);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: AppTheme.grey,
          ),
          SizedBox(height: 16),
          Text(
            'Data profil tidak ditemukan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: AppTheme.darkGrey,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Silakan login kembali untuk melihat profil',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetail(BuildContext context, AuthProvider authProvider) {
    final user = authProvider.user!;

    return RefreshIndicator(
      onRefresh: () async {
        await authProvider.fetchUserProfile();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header Card
            _buildProfileHeaderCard(user),

            const SizedBox(height: 24),

            // Profile Details Section
            _buildProfileDetailsSection(user),

            const SizedBox(height: 24),

            // Additional Information Section
            _buildAdditionalInfoSection(user),

            const SizedBox(height: 24),

            // Location Information Section
            _buildLocationInfoSection(user),

            const SizedBox(height: 24),

            // Account Information Section
            _buildAccountInfoSection(user),

            const SizedBox(height: 24),

            // Action Buttons
            _buildActionButtons(context, authProvider),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeaderCard(dynamic user) {
    final name = user.nama ?? user.name ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryRed.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Avatar
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppTheme.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.white.withValues(alpha: 0.3),
                width: 3,
              ),
            ),
            child: const Icon(
              Icons.person,
              size: 50,
              color: AppTheme.white,
            ),
          ),

          const SizedBox(height: 16),

          // Name
          Text(
            name.isNotEmpty ? name : 'Nama tidak tersedia',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.white,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppTheme.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Warga Surabaya',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetailsSection(dynamic user) {
    // Helper function to format date
    String formatDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) return 'Tidak tersedia';
      try {
        final date = DateTime.parse(dateStr);
        final months = [
          '',
          'Januari',
          'Februari',
          'Maret',
          'April',
          'Mei',
          'Juni',
          'Juli',
          'Agustus',
          'September',
          'Oktober',
          'November',
          'Desember'
        ];
        return '${date.day} ${months[date.month]} ${date.year}';
      } catch (e) {
        return dateStr;
      }
    }

    return _buildSection(
      title: 'Informasi Pribadi',
      icon: Icons.person_outline,
      children: [
        _buildDetailItem(
          icon: Icons.person,
          label: 'Nama Lengkap',
          value: user.nama ?? user.name ?? 'Tidak tersedia',
        ),
        _buildDetailItem(
          icon: Icons.badge,
          label: 'NIK',
          value: user.nik ?? 'Tidak tersedia',
        ),
        _buildDetailItem(
          icon: Icons.wc,
          label: 'Jenis Kelamin',
          value: user.jenisKelamin ?? user.sex ?? 'Tidak tersedia',
        ),
        _buildDetailItem(
          icon: Icons.cake,
          label: 'Tanggal Lahir',
          value: formatDate(user.dateOfBirth ?? user.date_of_birth),
        ),
      ],
    );
  }

  Widget _buildAdditionalInfoSection(dynamic user) {
    return _buildSection(
      title: 'Informasi Kontak',
      icon: Icons.contact_phone_outlined,
      children: [
        _buildDetailItem(
          icon: Icons.email,
          label: 'Email',
          value: user.email ?? 'Tidak tersedia',
        ),
        _buildDetailItem(
          icon: Icons.phone,
          label: 'Nomor Telepon',
          value: user.nomorTelepon ??
              user.noTelp ??
              user.phone ??
              'Tidak tersedia',
        ),
      ],
    );
  }

  Widget _buildLocationInfoSection(dynamic user) {
    // Handle address object from API response
    final address = user.address;

    // Check if any address data exists
    final hasAddressData = address != null &&
        ((address['address'] != null &&
                address['address'].toString().isNotEmpty) ||
            (address['kelurahan'] != null &&
                address['kelurahan'].toString().isNotEmpty) ||
            (address['kecamatan'] != null &&
                address['kecamatan'].toString().isNotEmpty) ||
            (address['kota_kabupaten'] != null &&
                address['kota_kabupaten'].toString().isNotEmpty) ||
            (address['provinsi'] != null &&
                address['provinsi'].toString().isNotEmpty));

    // Also check for legacy address fields
    final hasLegacyData = (user.alamat != null && user.alamat!.isNotEmpty) ||
        (user.kecamatan != null && user.kecamatan!.isNotEmpty) ||
        (user.kelurahan != null && user.kelurahan!.isNotEmpty);

    if (!hasAddressData && !hasLegacyData) {
      return const SizedBox.shrink(); // Don't show section if no data
    }

    List<Widget> addressItems = [];

    // Use new address structure first, fallback to legacy
    if (address != null) {
      if (address['address'] != null &&
          address['address'].toString().isNotEmpty) {
        addressItems.add(_buildDetailItem(
          icon: Icons.home,
          label: 'Alamat',
          value: address['address'].toString(),
        ));
      }

      if (address['kelurahan'] != null &&
          address['kelurahan'].toString().isNotEmpty) {
        addressItems.add(_buildDetailItem(
          icon: Icons.location_city,
          label: 'Kelurahan',
          value: address['kelurahan'].toString(),
        ));
      }

      if (address['kecamatan'] != null &&
          address['kecamatan'].toString().isNotEmpty) {
        addressItems.add(_buildDetailItem(
          icon: Icons.map,
          label: 'Kecamatan',
          value: address['kecamatan'].toString(),
        ));
      }

      if (address['kota_kabupaten'] != null &&
          address['kota_kabupaten'].toString().isNotEmpty) {
        addressItems.add(_buildDetailItem(
          icon: Icons.location_on,
          label: 'Kota/Kabupaten',
          value: address['kota_kabupaten'].toString(),
        ));
      }

      if (address['provinsi'] != null &&
          address['provinsi'].toString().isNotEmpty) {
        addressItems.add(_buildDetailItem(
          icon: Icons.public,
          label: 'Provinsi',
          value: address['provinsi'].toString(),
        ));
      }
    } else {
      // Fallback to legacy address fields
      if (user.alamat != null && user.alamat!.isNotEmpty) {
        addressItems.add(_buildDetailItem(
          icon: Icons.home,
          label: 'Alamat',
          value: user.alamat!,
        ));
      }

      if (user.kelurahan != null && user.kelurahan!.isNotEmpty) {
        addressItems.add(_buildDetailItem(
          icon: Icons.location_city,
          label: 'Kelurahan',
          value: user.kelurahan!,
        ));
      }

      if (user.kecamatan != null && user.kecamatan!.isNotEmpty) {
        addressItems.add(_buildDetailItem(
          icon: Icons.map,
          label: 'Kecamatan',
          value: user.kecamatan!,
        ));
      }
    }

    return _buildSection(
      title: 'Informasi Alamat',
      icon: Icons.location_on_outlined,
      children: addressItems,
    );
  }

  Widget _buildAccountInfoSection(dynamic user) {
    // Helper function to format date for display
    String formatLastLogin() {
      final now = DateTime.now();
      return 'Hari ini, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    }

    final status = user.status ?? 'Active';
    final isActive = status.toLowerCase() == 'active';

    return _buildSection(
      title: 'Informasi Akun',
      icon: Icons.security_outlined,
      children: [
        _buildDetailItem(
          icon: isActive ? Icons.verified_user : Icons.warning,
          label: 'Status Akun',
          value: isActive ? 'Aktif' : status,
          valueColor: isActive ? Colors.green : AppTheme.primaryRed,
        ),
        _buildDetailItem(
          icon: Icons.access_time,
          label: 'Terakhir Login',
          value: formatLastLogin(),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, AuthProvider authProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fitur edit profil akan segera hadir'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        icon: const Icon(Icons.edit, color: AppTheme.white),
        label: const Text(
          'Edit Profil',
          style: TextStyle(
            color: AppTheme.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryRed,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppTheme.lightGrey,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: AppTheme.lightGradient,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.primaryRed,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
              ],
            ),
          ),

          // Section Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryRed.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppTheme.primaryRed,
              size: 20,
            ),
          ),

          const SizedBox(width: 16),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? AppTheme.darkGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
