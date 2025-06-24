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
                setState(() {
                  isLoading = false;
                  errorMessage = error.description;
                });
              },
            ),
          )
          ..loadRequest(Uri.parse(widget.url));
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
                child: Text(
                  "Gagal memuat halaman.\n$errorMessage",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
