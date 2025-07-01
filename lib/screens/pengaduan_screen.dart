import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/app_header.dart';

class PengaduanScreen extends StatelessWidget {
  const PengaduanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              const AppHeader(
                title: 'Pengaduan',
                subtitle: 'Pemerintah Kota Surabaya',
                showBookmark: true,
              ),

              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.construction_rounded,
                          size: 80,
                          color: AppTheme.grey,
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Pengaduan',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Coming Soon',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.grey,
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Fitur ini sedang dalam pengembangan',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
