import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_theme.dart';
import 'dart:developer' as developer;

class WebViewScreen extends StatefulWidget {
  final String url;
  final String title;

  const WebViewScreen({
    super.key,
    required this.url,
    required this.title,
  });

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;
  double _loadingProgress = 0;
  bool _canGoBack = false;
  bool _canGoForward = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    // Validate and clean URL
    String cleanUrl = _validateAndCleanUrl(widget.url);

    developer.log('=== WebView Debug ===');
    developer.log('Original URL: ${widget.url}');
    developer.log('Clean URL: $cleanUrl');
    developer.log('====================');

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppTheme.white)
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
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            _updateNavigationButtons();
          },
          onWebResourceError: (WebResourceError error) {
            if (error.errorCode == -202) {
              // SSL Error, coba buka di browser eksternal
              _launchExternalUrl(widget.url);
              if (mounted) {
                Navigator.of(context).pop(); // Tutup WebView
              }
              return;
            }
            setState(() {
              _isLoading = false;
              _hasError = true;
              _errorMessage = error.description;
            });
            developer.log('WebView Error: ${error.description}');
          },
          onNavigationRequest: (NavigationRequest request) {
            // Handle different URL schemes
            if (_shouldHandleExternally(request.url)) {
              _launchExternalUrl(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );

    // Load the URL
    try {
      _controller.loadRequest(Uri.parse(cleanUrl));
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
        _errorMessage = 'Invalid URL format: $e';
      });
    }
  }

  Future<void> _updateNavigationButtons() async {
    try {
      final canGoBack = await _controller.canGoBack();
      final canGoForward = await _controller.canGoForward();
      setState(() {
        _canGoBack = canGoBack;
        _canGoForward = canGoForward;
      });
    } catch (e) {
      developer.log('Error updating navigation buttons: $e');
    }
  }

  String _validateAndCleanUrl(String url) {
    // Remove any whitespace
    url = url.trim();

    // If URL doesn't start with http:// or https://, add https://
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    // Replace any invalid characters
    url = url.replaceAll(' ', '%20');

    return url;
  }

  bool _shouldHandleExternally(String url) {
    // Handle non-web schemes externally
    return url.startsWith('tel:') ||
        url.startsWith('mailto:') ||
        url.startsWith('sms:') ||
        url.startsWith('whatsapp:') ||
        url.startsWith('market:') ||
        url.startsWith('intent:');
  }

  Future<void> _launchExternalUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Tidak dapat membuka: $url'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error membuka URL: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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
      _updateNavigationButtons();
    } else {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  void _goForward() async {
    if (await _controller.canGoForward()) {
      _controller.goForward();
      _updateNavigationButtons();
    }
  }

  void _shareUrl() async {
    try {
      // Get current URL from webview
      final currentUrl = await _controller.currentUrl();
      final urlToShare = currentUrl ?? widget.url;

      // Copy to clipboard
      await Clipboard.setData(ClipboardData(text: urlToShare));

      if (mounted) {
        // Show snackbar confirmation
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('URL disalin ke clipboard: $urlToShare'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
            action: SnackBarAction(
              label: 'Tutup',
              textColor: AppTheme.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
    } catch (e) {
      developer.log('Error sharing URL: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menyalin URL'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(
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

          // Navigation Bar
          _buildNavigationBar(),
        ],
      ),
    );
  }

  Widget _buildNavigationBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.white,
        border: Border(
          top: BorderSide(
            color: AppTheme.lightGrey,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Back Button
              IconButton(
                onPressed: _canGoBack ? _goBack : null,
                icon: Icon(
                  Icons.arrow_back_ios,
                  color: _canGoBack ? AppTheme.primaryRed : AppTheme.lightGrey,
                ),
                tooltip: 'Kembali',
                splashRadius: 24,
              ),

              // Forward Button
              IconButton(
                onPressed: _canGoForward ? _goForward : null,
                icon: Icon(
                  Icons.arrow_forward_ios,
                  color:
                      _canGoForward ? AppTheme.primaryRed : AppTheme.lightGrey,
                ),
                tooltip: 'Maju',
                splashRadius: 24,
              ),

              // Reload Button
              IconButton(
                onPressed: _reload,
                icon: const Icon(
                  Icons.refresh,
                  color: AppTheme.primaryRed,
                ),
                tooltip: 'Muat Ulang',
                splashRadius: 24,
              ),

              // Share Button
              IconButton(
                onPressed: _shareUrl,
                icon: const Icon(
                  Icons.share,
                  color: AppTheme.primaryRed,
                ),
                tooltip: 'Bagikan',
                splashRadius: 24,
              ),

              // External Browser Button
              IconButton(
                onPressed: () => _launchExternalUrl(widget.url),
                icon: const Icon(
                  Icons.open_in_browser,
                  color: AppTheme.primaryRed,
                ),
                tooltip: 'Buka di Browser',
                splashRadius: 24,
              ),
            ],
          ),
        ),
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
                    'Memuat halaman...',
                    style: TextStyle(
                      fontSize: 16,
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
                'Gagal Memuat Halaman',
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
                    'Terjadi kesalahan saat memuat halaman. Pastikan koneksi internet Anda stabil.',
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
                    onPressed: () => _launchExternalUrl(widget.url),
                    icon: const Icon(Icons.open_in_browser),
                    label: const Text('Buka di Browser'),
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
