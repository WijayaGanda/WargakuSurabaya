import 'package:flutter/material.dart';
import 'package:wargaku/views/widget/appbar.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewServiceApp extends StatefulWidget {
  final String url;

  const WebViewServiceApp({super.key, required this.url});

  @override
  State<WebViewServiceApp> createState() => _WebViewServiceAppState();
}

class _WebViewServiceAppState extends State<WebViewServiceApp> {
  late final WebViewController _controller;
  bool isLoading = true;
  String errorMessage = '';
  bool hasRetried = false;

  @override
  void initState() {
    super.initState();

    _controller =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageStarted: (_) {
                setState(() {
                  isLoading = true;
                  errorMessage = '';
                });

                // Timeout manual fallback
                Future.delayed(const Duration(seconds: 50), () {
                  if (mounted && isLoading && errorMessage.isEmpty) {
                    setState(() {
                      isLoading = false;
                      errorMessage = 'Waktu tunggu habis. Silakan coba lagi.';
                    });
                  }
                });
              },
              onPageFinished: (_) {
                setState(() => isLoading = false);
              },
              onWebResourceError: (error) {
                debugPrint("WebView Error: ${error.description}");
                if (!hasRetried &&
                    (error.description.contains("net::ERR_TIMED_OUT") ||
                        error.description.contains(
                          "net::ERR_CONNECTION_CLOSED",
                        ))) {
                  hasRetried = true;
                  Future.delayed(const Duration(milliseconds: 500), () {
                    _controller.loadRequest(Uri.parse(widget.url));
                  });
                } else {
                  setState(() {
                    isLoading = false;
                    errorMessage = error.description;
                  });
                }
              },
            ),
          );

    // Delay awal sebelum load, agar WebView siap
    Future.delayed(const Duration(milliseconds: 300), () {
      _controller.loadRequest(Uri.parse(widget.url));
    });
  }

  void _retryLoading() {
    setState(() {
      isLoading = true;
      errorMessage = '';
      hasRetried = false;
    });
    _controller.loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        true,
        "Detail Layanan",
        const Color(0xffb31536),
        const Color.fromARGB(255, 255, 104, 154),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (isLoading) const Center(child: CircularProgressIndicator()),
          if (errorMessage.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Gagal memuat halaman.\n$errorMessage",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _retryLoading,
                      child: const Text("Coba Lagi"),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
