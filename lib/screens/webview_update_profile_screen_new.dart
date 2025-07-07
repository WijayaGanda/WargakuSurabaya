import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../providers/auth_provider.dart';
import '../utils/app_theme.dart';
import 'dart:developer' as developer;

class WebViewUpdateProfileScreen extends StatefulWidget {
  final String url;
  final String? tokenMedcen;

  const WebViewUpdateProfileScreen({
    super.key,
    required this.url,
    this.tokenMedcen,
  });

  @override
  State<WebViewUpdateProfileScreen> createState() =>
      _WebViewUpdateProfileScreenState();
}

class _WebViewUpdateProfileScreenState
    extends State<WebViewUpdateProfileScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;
  double _loadingProgress = 0;
  Timer? _statusCheckTimer;
  bool _isCheckingStatus = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _startStatusMonitoring();
  }

  void _initializeWebView() {
    String cleanUrl = _validateAndCleanUrl(widget.url);

    developer.log('=== WebView Update Profile Debug ===');
    developer.log('Original URL: ${widget.url}');
    developer.log('Clean URL: $cleanUrl');
    developer.log('TokenMedcen: ${widget.tokenMedcen}');
    developer.log('===================================');

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppTheme.white)
      ..setUserAgent(
          'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.114 Mobile Safari/537.36')
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            setState(() {
              _loadingProgress = progress / 100;
            });
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
              _hasError = false;
              _errorMessage = null;
            });
            developer.log('Page started loading: $url');
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            developer.log('Page finished loading: $url');

            // Check if this is a success page
            _checkForProfileUpdateSuccess(url);
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _isLoading = false;
              _hasError = true;
              _errorMessage = error.description;
            });
            developer.log('WebView Error: ${error.description}');
          },
          onNavigationRequest: (NavigationRequest request) {
            developer.log('Navigation request: ${request.url}');

            // Allow navigation to wargaku and related domains
            if (request.url.contains('wargaku.surabaya.go.id') ||
                request.url.contains('surabaya.go.id') ||
                request.url.startsWith('https://')) {
              return NavigationDecision.navigate;
            }

            return NavigationDecision.prevent;
          },
        ),
      );

    // Load the URL
    try {
      _controller.loadRequest(
        Uri.parse(cleanUrl),
        headers: {
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
          if (widget.tokenMedcen != null)
            'Authorization': 'Bearer ${widget.tokenMedcen}',
        },
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Invalid URL format: $e';
      });
    }
  }

  String _validateAndCleanUrl(String url) {
    url = url.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }
    url = url.replaceAll(' ', '%20');
    return url;
  }

  void _startStatusMonitoring() {
    // Check status every 5 seconds
    _statusCheckTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!_isCheckingStatus) {
        _checkLoginStatus();
      }
    });
  }

  Future<void> _checkLoginStatus() async {
    if (!mounted || _isCheckingStatus) return;

    _isCheckingStatus = true;

    try {
      final authProvider = context.read<AuthProvider>();

      // Extract credentials from URL for status check
      final uri = Uri.parse(widget.url);
      final queryParams = uri.queryParameters;

      String? username;
      String? password;

      // Try to extract login credentials from URL parameters
      if (queryParams.containsKey('res_body[login]')) {
        username = queryParams['res_body[login]'];
      } else if (queryParams.containsKey('profileMedcen[login]')) {
        username = queryParams['profileMedcen[login]'];
      }

      if (queryParams.containsKey('user_password')) {
        password = queryParams['user_password'];
      }

      if (username != null && password != null) {
        // Try to login and check if status changed to 200
        final response = await http.post(
          Uri.parse('https://wargaku.surabaya.go.id/api/v1/auth/login'),
          body: {
            'username': username,
            'password': password,
          },
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final statusCode = data['statusCode'];

          developer.log('Status check result - StatusCode: $statusCode');

          if (statusCode == 200) {
            // Status changed to 200, user registration is complete
            _handleProfileUpdateComplete();
            return;
          }
        }
      }
    } catch (e) {
      developer.log('Error checking login status: $e');
    } finally {
      _isCheckingStatus = false;
    }
  }

  void _checkForProfileUpdateSuccess(String url) {
    // Check if the URL indicates successful profile update
    if (url.contains('success') ||
        url.contains('berhasil') ||
        url.contains('complete') ||
        url.contains('selesai')) {
      _handleProfileUpdateComplete();
    }
  }

  void _handleProfileUpdateComplete() {
    if (!mounted) return;

    _statusCheckTimer?.cancel();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle,
          color: Colors.green,
          size: 64,
        ),
        title: const Text(
          'Profil Berhasil Diperbarui',
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'Profil Anda telah berhasil diperbarui. Silakan login kembali untuk melanjutkan.',
          textAlign: TextAlign.center,
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                _returnToLogin();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Login Sekarang'),
            ),
          ),
        ],
      ),
    );
  }

  void _returnToLogin() {
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    authProvider.logout();

    // Navigate back to login screen
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _reload() {
    setState(() {
      _hasError = false;
      _errorMessage = null;
    });
    _controller.reload();
  }

  void _goBack() async {
    if (await _controller.canGoBack()) {
      _controller.goBack();
    } else {
      _showExitConfirmation();
    }
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari Update Profil'),
        content: const Text(
            'Apakah Anda yakin ingin keluar? Proses update profil belum selesai.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to previous screen
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _statusCheckTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Update Profil',
          style: TextStyle(
            color: AppTheme.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.primaryRed,
        foregroundColor: AppTheme.white,
        elevation: 0,
        leading: IconButton(
          onPressed: _goBack,
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
          if (_isCheckingStatus)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Progress Bar
          if (_isLoading && _loadingProgress > 0)
            LinearProgressIndicator(
              value: _loadingProgress,
              backgroundColor: AppTheme.lightGrey,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
            ),

          // Content
          Expanded(
            child: _hasError ? _buildErrorView() : _buildWebView(),
          ),
        ],
      ),
    );
  }

  Widget _buildWebView() {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_isLoading && _loadingProgress == 0)
          Container(
            color: AppTheme.white,
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: AppTheme.primaryRed,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Memuat halaman update profil...',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Mohon tunggu, proses ini mungkin membutuhkan waktu',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildErrorView() {
    return Container(
      color: AppTheme.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 80,
                color: AppTheme.grey,
              ),
              const SizedBox(height: 24),
              const Text(
                'Gagal Memuat Halaman Update Profil',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage ??
                    'Terjadi kesalahan saat memuat halaman. Pastikan koneksi internet Anda stabil dan coba lagi.',
                style: const TextStyle(
                  fontSize: 16,
                  color: AppTheme.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                      foregroundColor: AppTheme.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Kembali'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryRed,
                      side: const BorderSide(color: AppTheme.primaryRed),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
