import 'package:flutter/material.dart';
import 'welcome_page.dart';
import 'ocr_page.dart';
import 'about_page.dart';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amharic OCR',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const WelcomePage(), // Set WelcomePage as initial screen
      routes: {
        '/ocr': (context) => const OCRPage(),
        '/about': (context) => const AboutPage(), // Define named route
      },
      debugShowCheckedModeBanner: false,
    );
  }
}