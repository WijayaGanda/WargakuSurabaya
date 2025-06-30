import 'package:flutter/material.dart';
import 'package:pandabar/pandabar.dart';
import 'package:wargaku/views/pages/event_page.dart';
import 'package:wargaku/views/pages/home_page.dart';
import 'package:wargaku/views/pages/login.dart';
import 'package:wargaku/views/pages/pengaduan.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'dart:io';

class Bottomnavigationbar extends StatefulWidget {
  const Bottomnavigationbar({super.key});

  @override
  State<Bottomnavigationbar> createState() => _BottomnavigationbarState();
}

class _BottomnavigationbarState extends State<Bottomnavigationbar> {
  String currentPageId = 'Home';

  void openDialer() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: '081818455048');
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Gagal membuka dialer')));
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget currentPage;

    switch (currentPageId) {
      case 'Home':
        currentPage = const HomePage();
        break;
      case 'Agenda':
        currentPage = const EventPage();
        break;
      case 'Pengaduan':
        currentPage = const Pengaduan();
        break;
      case 'Pengaturan':
        currentPage = const LoginPage();
        break;
      default:
        currentPage = const HomePage();
    }

    return Scaffold(
      extendBody: true,
      body: Padding(padding: EdgeInsets.only(bottom: 80), child: currentPage),
      bottomNavigationBar: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PandaBar(
            backgroundColor: Colors.white,
            buttonColor: Colors.grey,
            buttonSelectedColor: const Color(0xffb31536),
            fabIcon: const Icon(Icons.call, color: Colors.white),
            fabColors: [
              Color(0xffb31536),
              const Color.fromARGB(255, 255, 104, 154),
            ],
            onFabButtonPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) {
                  return Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.call, color: Colors.pink),
                          title: const Text('Telepon 112'),
                          onTap: () {
                            Navigator.pop(context);
                            openDialer();
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
            buttonData: [
              PandaBarButtonData(id: 'Home', icon: Icons.home, title: 'Home'),
              PandaBarButtonData(
                id: 'Agenda',
                icon: Icons.event,
                title: 'Agenda',
              ),
              PandaBarButtonData(
                id: 'Pengaduan',
                icon: Icons.chat,
                title: 'Pengaduan',
              ),
              PandaBarButtonData(
                id: 'Pengaturan',
                icon: Icons.settings,
                title: 'Pengaturan',
              ),
            ],
            onChange: (id) {
              setState(() {
                currentPageId = id!;
              });
            },
          ),
          // Overlay text on FAB
          Positioned(
            bottom: 28,
            child: Column(
              children: [
                Text(
                  '112',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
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
