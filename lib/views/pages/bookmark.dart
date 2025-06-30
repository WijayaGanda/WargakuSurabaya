import 'package:flutter/material.dart';
import 'package:wargaku/provider/app_provider.dart';
import 'package:wargaku/views/pages/webview_service.dart';
import 'package:wargaku/views/widget/appbar.dart';
import 'package:provider/provider.dart';
import 'package:wargaku/views/widget/card.dart';

class Bookmark extends StatelessWidget {
  const Bookmark({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final bookmarks = provider.bookmarkedApps;

    return Scaffold(
      appBar: CustomAppBar(
        true,
        "Halaman Bookmark",
        Color(0xffb31536),
        const Color.fromARGB(255, 255, 104, 154),
      ),
      body:
          bookmarks.isEmpty
              ? const Center(child: Text("Belum ada layanan yang disimpan."))
              : ListView.builder(
                itemCount: bookmarks.length,
                itemBuilder: (context, index) {
                  final app = bookmarks[index];
                  return CustomCard(
                    title: app.nameapp,
                    desc: app.description,
                    logo: app.image,
                    isBookmarked: provider.isBookmarked(app),
                    ontap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WebViewServiceApp(url: app.homeurl),
                        ),
                      );
                    },
                    bookmark: () {
                      provider.toggleBookmark(app);
                    },
                  );
                },
              ),
    );
  }
}
