import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import '../models/terms_and_conditions_model.dart';
import '../services/api_service.dart';
import '../utils/app_theme.dart';

class TermsAndConditionsModal extends StatefulWidget {
  final String? accessToken; // Optional, for authenticated requests
  final bool isPrivacyPolicy; // To distinguish between terms and privacy policy
  final String? idMTampilan; // Dynamic ID for privacy policy display

  const TermsAndConditionsModal({
    super.key,
    this.accessToken,
    this.isPrivacyPolicy = false,
    this.idMTampilan,
  });

  @override
  State<TermsAndConditionsModal> createState() =>
      _TermsAndConditionsModalState();

  /// Static method to show the modal
  static Future<void> show(BuildContext context,
      {String? accessToken,
      bool isPrivacyPolicy = false,
      String? idMTampilan}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return TermsAndConditionsModal(
          accessToken: accessToken,
          isPrivacyPolicy: isPrivacyPolicy,
          idMTampilan: idMTampilan,
        );
      },
    );
  }
}

class _TermsAndConditionsModalState extends State<TermsAndConditionsModal> {
  final ApiService _apiService = ApiService();
  TermsAndConditionsModel? _termsData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadTermsAndConditions();
  }

  Future<void> _loadTermsAndConditions() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      TermsAndConditionsResponse response;

      // Check if we need to load privacy policy or terms and conditions
      if (widget.isPrivacyPolicy) {
        // Get dynamic idMTampilan if not provided
        String idMTampilan =
            widget.idMTampilan ?? await _apiService.getPrivacyPolicyDisplayId();

        // Load privacy policy using the new API method with dynamic idMTampilan
        response = await _apiService.getPrivacyPolicy(
          accessToken: widget.accessToken,
          idMTampilan: idMTampilan,
        );
      } else {
        // Load terms and conditions using existing methods
        if (widget.accessToken != null && widget.accessToken!.isNotEmpty) {
          response = await _apiService
              .getTermsAndConditionsWithAuth(widget.accessToken!);
        } else {
          // Use the updated method with id_m_tampilan parameter
          response = await _apiService.getTermsAndConditions(idMTampilan: '1');
        }
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          if (response.success && response.data != null) {
            _termsData = response.data;
          } else {
            _errorMessage = response.message.isNotEmpty
                ? response.message
                : widget.isPrivacyPolicy
                    ? 'Gagal memuat kebijakan privasi'
                    : 'Gagal memuat ketentuan layanan';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = widget.isPrivacyPolicy
              ? 'Terjadi kesalahan saat memuat kebijakan privasi: $e'
              : 'Terjadi kesalahan saat memuat ketentuan layanan: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
      
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey[200]!),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.isPrivacyPolicy
                        ? 'Kebijakan Privasi'
                        : 'Ketentuan Layanan',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryRed,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    color: Colors.grey[600],
                  ),
                ],
              ),
            ),
      
            // Content
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppTheme.primaryRed),
            SizedBox(height: 16),
            Text(
              'Memuat ketentuan layanan...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadTermsAndConditions,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: Colors.white,
              ),
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (_termsData == null) {
      return _buildFallbackContent();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // // Last updated
          Text(
            'Terakhir diperbarui: ${_termsData!.updatedAt != null ? _formatDate(_termsData!.updatedAt!) : _formatDate(_termsData!.createdAt)}',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 24),

          // Content
          Html(
            data: _termsData!.content,
            style: {
              "body": Style(
                fontSize: FontSize(14),
                lineHeight: const LineHeight(1.6),
                color: Colors.black87,
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
              ),
              "p": Style(
                fontSize: FontSize(14),
                lineHeight: const LineHeight(1.6),
                color: Colors.black87,
                margin: Margins.only(bottom: 12),
              ),
              "ol": Style(
                margin: Margins.only(bottom: 16),
                padding: HtmlPaddings.only(left: 20),
              ),
              "li": Style(
                fontSize: FontSize(14),
                lineHeight: const LineHeight(1.6),
                color: Colors.black87,
                margin: Margins.only(bottom: 8),
              ),
              "strong": Style(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryRed,
              ),
              "div": Style(
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
              ),
              ".terms-container": Style(
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
              ),
              ".terms-title": Style(
                fontSize: FontSize(16),
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                margin: Margins.only(bottom: 16),
              ),
            },
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildFallbackContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fallback content when API is not available

          Text(
            'Terakhir diperbarui: ${_formatDate(DateTime.now())}',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            '''Selamat datang di Aplikasi Wargaku!

Dengan menggunakan aplikasi ini, Anda setuju untuk terikat oleh ketentuan layanan berikut:

1. PENERIMAAN KETENTUAN
Dengan mengakses dan menggunakan aplikasi Wargaku, Anda menyetujui untuk mematuhi semua ketentuan layanan yang tercantum dalam dokumen ini.

2. PENGGUNAAN APLIKASI
- Aplikasi ini disediakan untuk melayani kebutuhan warga dalam mengakses layanan pemerintah Kota Surabaya
- Anda bertanggung jawab atas keakuratan informasi yang Anda berikan
- Dilarang menggunakan aplikasi untuk tujuan yang melanggar hukum

3. PRIVASI DAN KEAMANAN DATA
- Kami berkomitmen melindungi privasi dan keamanan data pribadi Anda
- Data yang dikumpulkan akan digunakan sesuai dengan kebijakan privasi yang berlaku
- Anda bertanggung jawab menjaga kerahasiaan akun dan kata sandi

4. LAYANAN DAN FITUR
- Kami berusaha memberikan layanan terbaik, namun tidak menjamin ketersediaan layanan 100%
- Fitur dan layanan dapat berubah sewaktu-waktu tanpa pemberitahuan sebelumnya

5. TANGGUNG JAWAB PENGGUNA
- Gunakan aplikasi dengan bijak dan bertanggung jawab
- Laporkan masalah teknis atau penyalahgunaan yang Anda temukan
- Patuhi peraturan perundang-undangan yang berlaku

6. PEMBATASAN TANGGUNG JAWAB
Pemerintah Kota Surabaya tidak bertanggung jawab atas kerugian yang timbul akibat penggunaan aplikasi ini.

7. PERUBAHAN KETENTUAN
Ketentuan ini dapat berubah sewaktu-waktu. Perubahan akan diberitahukan melalui aplikasi.

Dengan melanjutkan penggunaan aplikasi, Anda dianggap telah membaca, memahami, dan menyetujui seluruh ketentuan layanan ini.

Untuk pertanyaan atau saran, hubungi:
Email: info@surabaya.go.id
Telepon: (031) 123-4567

Terima kasih telah menggunakan Aplikasi Wargaku!''',
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
