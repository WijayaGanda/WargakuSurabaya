import 'package:flutter/material.dart';
import 'package:wargaku/models/app_api.dart';
import 'package:wargaku/views/pages/bookmark.dart';
import 'package:wargaku/views/pages/webview_service.dart';
import 'package:wargaku/views/widget/card.dart';
import 'package:provider/provider.dart';
import '/provider/app_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedCategoryId = '';
  String searchQuery = '';
  String selectedCategory = "Semua";
  bool isBookmarked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      provider.fetchApp();
      provider.fetchKategoriapps();
    });
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 4 && hour < 11) return "Selamat Pagi";
    if (hour >= 11 && hour < 15) return "Selamat Siang";
    if (hour >= 15 && hour < 18) return "Selamat Sore";
    return "Selamat Malam";
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final String userName = "Wijaya";

    // 🔄 Kelompokkan data berdasarkan kategori
    final Map<String, List<AppApi>> groupedApps = {};
    for (var app in provider.appapi) {
      final matchCategory =
          selectedCategoryId.isEmpty ||
          app.applicationcategoriesid == selectedCategoryId;
      final matchSearch =
          searchQuery.isEmpty ||
          app.nameapp.toLowerCase().contains(searchQuery);

      if (matchCategory && matchSearch) {
        groupedApps.putIfAbsent(app.namecategories, () => []).add(app);
      }
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          padding: const EdgeInsets.only(top: 50, left: 20, right: 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xffb31536), Color.fromARGB(255, 255, 104, 154)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    getGreeting(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userName,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Bookmark()),
                      );
                    },
                    icon: const Icon(Icons.bookmark, color: Colors.white),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.line_weight_rounded,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        toolbarHeight: 100,
      ),

      body:
          provider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // 🔍 Search
                      TextField(
                        decoration: InputDecoration(
                          hintText: "Search",
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value.toLowerCase();
                          });
                        },
                      ),
                      const SizedBox(height: 10),

                      // 🏷️ Filter Kategori
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: const Text("Semua"),
                              selected: selectedCategoryId.isEmpty,
                              onSelected: (_) {
                                setState(() => selectedCategoryId = '');
                              },
                            ),
                            ...provider.kategoriapp.map(
                              (k) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: FilterChip(
                                  label: Text(k.nama),
                                  selected: selectedCategoryId == k.id,
                                  onSelected: (_) {
                                    setState(() => selectedCategoryId = k.id);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 15),

                      // 📦 Konten berdasarkan kategori
                      ...groupedApps.entries.map(
                        (entry) => buildCategoryCard(entry.key, entry.value),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget buildCategoryCard(String title, List<AppApi> apps) {
    final provider = Provider.of<AppProvider>(context);
    return Card(
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            ...apps.map(
              (app) => CustomCard(
                logo: app.image,
                title: app.nameapp,
                desc: app.description,
                ontap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WebViewServiceApp(url: app.homeurl),
                    ),
                  );
                },
                isBookmarked: provider.isBookmarked(app),
                bookmark: () {
                  provider.toggleBookmark(app);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
