import 'package:flutter/material.dart';
import 'package:wargaku/views/widget/appbar.dart';
import 'package:webview_flutter/webview_flutter.dart';

class EventWebViewPage extends StatefulWidget {
  final String url;

  const EventWebViewPage({super.key, required this.url});

  @override
  State<EventWebViewPage> createState() => _EventWebViewPageState();
}

class _EventWebViewPageState extends State<EventWebViewPage> {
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
              },
              onPageFinished: (_) {
                setState(() => isLoading = false);
              },
              onWebResourceError: (error) {
                if (!hasRetried &&
                    error.description.contains("net::ERR_TIMED_OUT")) {
                  // Retry sekali jika timeout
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
        "Detail Agenda ",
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
