import 'package:flutter/material.dart';
import 'package:responsive_navigation_bar/responsive_navigation_bar.dart';
import 'package:wargaku/views/pages/event_page.dart';
import 'package:wargaku/views/pages/home_page.dart';
import 'package:wargaku/views/pages/login.dart';
import 'package:wargaku/views/pages/pengaduan.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class Bottomnavigationbar extends StatefulWidget {
  const Bottomnavigationbar({super.key});

  @override
  State<Bottomnavigationbar> createState() => _BottomnavigationbarState();
}

class _BottomnavigationbarState extends State<Bottomnavigationbar> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomePage(),
    EventPage(),
    Pengaduan(),
    LoginPage(),
  ];

  void changeTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      // extendBody: true,
      bottomNavigationBar: ResponsiveNavigationBar(
        selectedIndex: _selectedIndex,
        onTabChange: changeTab,
        // showActiveButtonText: false,
        textStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        navigationBarButtons: const <NavigationBarButton>[
          NavigationBarButton(
            text: 'Home',
            icon: Icons.home_filled,
            backgroundGradient: LinearGradient(
              colors: [Color(0xffb31536), Color.fromARGB(255, 255, 104, 154)],
            ),
          ),
          NavigationBarButton(
            text: 'Agenda',
            icon: Icons.event,
            backgroundGradient: LinearGradient(
              colors: [Color(0xffb31536), Color.fromARGB(255, 255, 104, 154)],
            ),
          ),
          NavigationBarButton(
            text: 'Pengaduan',
            icon: FontAwesomeIcons.robot,
            backgroundGradient: LinearGradient(
              colors: [Color(0xffb31536), Color.fromARGB(255, 255, 104, 154)],
            ),
          ),
          NavigationBarButton(
            text: 'Pengaturan',
            icon: Icons.settings,
            backgroundGradient: LinearGradient(
              colors: [Color(0xffb31536), Color.fromARGB(255, 255, 104, 154)],
            ),
          ),
        ],
      ),
    );
  }
}
