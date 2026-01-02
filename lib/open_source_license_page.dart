import 'package:flutter/material.dart';

class OpenSourceLicensePage extends StatelessWidget {
  const OpenSourceLicensePage({Key? key}) : super(key: key);

  // Define your custom colors (consistent with other pages)
  static const Color amdBlue = Color(0xFF193C8D); // Deep, rich blue
  static const Color amdTeal = Color(0xFF21B6B2); // Vibrant teal
  static const Color amdWhite = Color(0xFFFFFFFF); // White background/text
  static const Color amdDarkGray = Color(0xFF8C8C8C); // Medium to dark gray

  final String _licenseContent = """
MIT License

Copyright (c) [Year] [Your Name or Company Name]

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
""";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Open Source Licenses'),
        backgroundColor: amdBlue, // AppBar background color
        foregroundColor: amdWhite, // AppBar text/icon color
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acknowledging Our Foundations',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'This application leverages various open-source libraries and technologies, contributing to its functionality and innovation. We deeply appreciate the open-source community\'s efforts. Below is a sample license typically used for such projects.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 30),

            Text(
              'MIT License (Example)',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdTeal, // Section heading color
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: amdDarkGray.withOpacity(0.05), // Light background for code/license text
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: amdDarkGray.withOpacity(0.3)),
              ),
              child: Text(
                _licenseContent,
                style: const TextStyle(
                  fontFamily: 'monospace', // Use a monospace font for code-like text
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 30),

            Text(
              'Note:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This page provides an example of a common open-source license (MIT). A real application would typically include a complete list of all open-source licenses relevant to its dependencies. You can usually find a generated list via `flutter pub deps --json` or by accessing Flutter\'s built-in `LicensePage` (via `showLicensePage` function) for more comprehensive information on Flutter and Dart packages.',
              style: TextStyle(fontSize: 14, color: Colors.black54, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}