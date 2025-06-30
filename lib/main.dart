import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wargaku/provider/app_provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:wargaku/views/pages/welcome_page.dart';
import 'package:wargaku/provider/event_provider.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  WebViewPlatform.instance = AndroidWebViewPlatform();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Poppins'),
      home: const WelcomePage(),
    );
  }
}
