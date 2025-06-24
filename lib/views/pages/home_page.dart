import 'package:flutter/material.dart';
import 'package:wargaku/views/widget/card.dart';
import 'package:wargaku/views/widget/custombutton.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedCategory = "Semua";
  bool isBookmarked = false;

  @override
  Widget build(BuildContext context) {
    final Map<String, List<Widget>> categoryCards = {
      "Kesehatan": [
        CustomCard(
          logo: 'assets/images/logo-wargaku.png',
          title: "Puskesmas",
          desc: "Informasi fasilitas kesehatan",
          isBookmarked: isBookmarked,
          ontap: () {},
          bookmark: () {
            setState(() {
              isBookmarked = !isBookmarked;
            });
            print("Bookmark klik: $isBookmarked");
          },
        ),
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "Puskesmas",
          desc:
              "Layanan informasi mengenai lokasi dan fasilitas kesehatan di Kota Surabaya.",
          bookmark: () {
            print("Hello");
          },
        ),
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "Puskeswan",
          desc: "Layanan Puskeswan",
          bookmark: () {
            print("Hello");
          },
        ),
      ],
      "Pendidikan": [
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "Surabaya Belajar",
          desc: "Layanan pendidikan Surabaya",
          bookmark: () {
            print("Hello");
          },
        ),
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "Sinau Bareng",
          desc: "Layanan sinau bareng",
          bookmark: () {
            print("Hello");
          },
        ),
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "PPDB",
          desc: "Layanan PPDB",
          bookmark: () {
            print("Hello");
          },
        ),
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "Pelayanan Online",
          desc: "Layanan PPDB",
          bookmark: () {
            print("Hello");
          },
        ),
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "SIPUS",
          desc: "SIPUS",
          bookmark: () {
            print("Hello");
          },
        ),
      ],
      "Kemiskinan": [
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "Cek Gamis",
          desc: "Cek Gamis",
          bookmark: () {
            print("Hello");
          },
        ),
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "Penerbitan SKMM",
          desc: "SKMM",
          bookmark: () {
            print("Hello");
          },
        ),
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "Permohonan Alat Bantu Disabilitas",
          desc: "SIPUS",
          bookmark: () {
            print("Hello");
          },
        ),
      ],
      "Pengaduan & Informasi": [
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "PPID",
          desc: "SIPUS",
          bookmark: () {
            print("Hello");
          },
        ),
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "SKM",
          desc: "SIPUS",
          bookmark: () {
            print("Hello");
          },
        ),
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "BLC",
          desc: "SIPUS",
          bookmark: () {
            print("Hello");
          },
        ),
      ],
      "Perizinan": [
        CustomCard(
          ontap: () {},
          logo: 'assets/images/logo-wargaku.png',
          title: "SSW ALFA",
          desc: "SIPUS",
          bookmark: () {
            print("Hello");
          },
        ),
      ],
    };

    List<String> categories = [
      "Semua",
      "Kesehatan",
      "Pendidikan",
      "Kemiskinan",
      "Pengaduan & Informasi",
      "Perizinan",
    ];
    List<Widget> content = [];

    if (selectedCategory == "Semua") {
      categoryCards.forEach((key, value) {
        content.add(buildCategoryCard(key, value));
      });
    } else if (categoryCards.containsKey(selectedCategory)) {
      content.add(
        buildCategoryCard(selectedCategory, categoryCards[selectedCategory]!),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hello World", style: TextStyle(color: Colors.white)),
        leading: const CircleAvatar(
          child: Icon(Icons.person, color: Colors.white),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xffb31536), Color.fromARGB(255, 255, 104, 154)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.bookmark),
            iconSize: 30,
            color: Colors.white,
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.line_weight_rounded),
            iconSize: 30,
            color: Colors.white,
          ),
          const SizedBox(width: 20),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Search
              TextField(
                decoration: InputDecoration(
                  hintText: "Search",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Filter Horizontal Button
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children:
                      categories.map((cat) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: CustomButton(
                            text: cat,
                            onPressed: () {
                              setState(() {
                                selectedCategory = cat;
                              });
                            },
                          ),
                        );
                      }).toList(),
                ),
              ),
              const SizedBox(height: 15),

              // Dynamic Content
              ...content,
            ],
          ),
        ),
      ),
    );
  }

  Widget buildCategoryCard(String title, List<Widget> cards) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...cards,
          ],
        ),
      ),
    );
  }
}
