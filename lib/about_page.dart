import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About AOCR'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 60,
                  // backgroundImage: AssetImage('assets/icon.png'),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Amharic OCR Scanner',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'Version 1.0.0',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const Divider(height: 30),
              const Text(
                'How to Use the App',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFeatureItem('1. Use scanned images only'),
                  _buildFeatureItem('2. Background must be grayscale or black and white'),
                  _buildFeatureItem('3. Ensure good lighting when scanning'),
                  _buildFeatureItem('4. Text should be clear and properly aligned'),
                  _buildFeatureItem('5. Avoid shadows or reflections on the document'),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'About the App',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'AOCR is an Optical Character Recognition app specifically designed for Amharic text. '
                'It allows you to extract text from images and convert it into editable and shareable formats.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              const Text(
                'Features',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildFeatureItem('Extract Amharic text from images'),
                  _buildFeatureItem('Save results as PDF or text files'),
                  _buildFeatureItem('Edit recognized text'),
                  _buildFeatureItem('Scan history tracking'),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Developed By',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const ListTile(
                leading: Icon(Icons.person),
                title: Text('HABT P.L.C'),
                subtitle: Text('habt@gmail.com'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3, right: 8),
            child: Icon(Icons.check_circle, size: 16, color: Colors.green),
          ),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}