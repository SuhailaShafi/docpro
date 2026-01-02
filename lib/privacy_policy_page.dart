import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({Key? key}) : super(key: key);

  // Define your custom colors (consistent with other pages)
  static const Color amdBlue = Color(0xFF193C8D); // Deep, rich blue
  static const Color amdTeal = Color(0xFF21B6B2); // Vibrant teal
  static const Color amdWhite = Color(0xFFFFFFFF); // White background/text
  // static const Color amdDarkGray = Color(0xFF8C8C8C); // Not directly used here for large elements

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: amdBlue, // AppBar background color
        foregroundColor: amdWhite, // AppBar text/icon color
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Privacy Matters to Us',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'This Privacy Policy describes how [Your App Name] (the "App", "we", "us", or "our") collects, uses, and discloses your information when you use our mobile application.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 30),

            // --- Section 1: Information We Collect ---
            Text(
              '1. Information We Collect',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdTeal, // Using teal for section headings
              ),
            ),
            SizedBox(height: 8),
            Text(
              'We collect various types of information for different purposes to provide and improve our service to you.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Padding(
              padding: EdgeInsets.only(left: 16.0, top: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• Personal Data: While using our App, we may ask you to provide us with certain personally identifiable information that can be used to contact or identify you ("Personal Data"). This may include, but is not limited to: email address, first name and last name, phone number, address, state, province, ZIP/postal code, city, and date of birth.'),
                  SizedBox(height: 8),
                  Text('• Usage Data: We may also collect information about how the App is accessed and used ("Usage Data"). This Usage Data may include information such as your device\'s Internet Protocol address (e.g., IP address), device type, operating system, unique device identifiers, browser type, browser version, the pages of our App that you visit, the time and date of your visit, the time spent on those pages, unique device identifiers and other diagnostic data.'),
                ],
              ),
            ),
            SizedBox(height: 30),

            // --- Section 2: Use of Data ---
            Text(
              '2. Use of Data',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdTeal,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'We use the collected data for various purposes:',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Padding(
              padding: EdgeInsets.only(left: 16.0, top: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• To provide and maintain our App.'),
                  SizedBox(height: 4),
                  Text('• To notify you about changes to our service.'),
                  SizedBox(height: 4),
                  Text('• To allow you to participate in interactive features of our App when you choose to do so.'),
                  SizedBox(height: 4),
                  Text('• To provide customer support.'),
                  SizedBox(height: 4),
                  Text('• To monitor the usage of our App.'),
                  SizedBox(height: 4),
                  Text('• To detect, prevent and address technical issues.'),
                ],
              ),
            ),
            SizedBox(height: 30),

            // --- Section 3: Disclosure of Data ---
            Text(
              '3. Disclosure of Data',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdTeal,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'We may disclose your Personal Data in the good faith belief that such action is necessary to:',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Padding(
              padding: EdgeInsets.only(left: 16.0, top: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• To comply with a legal obligation.'),
                  SizedBox(height: 4),
                  Text('• To protect and defend the rights or property of [Your App Name].'),
                  SizedBox(height: 4),
                  Text('• To prevent or investigate possible wrongdoing in connection with the App.'),
                  SizedBox(height: 4),
                  Text('• To protect the personal safety of users of the App or the public.'),
                  SizedBox(height: 4),
                  Text('• To protect against legal liability.'),
                ],
              ),
            ),
            SizedBox(height: 30),

            // --- Contact Us ---
            Text(
              'Contact Us',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'If you have any questions about this Privacy Policy, please contact us:',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Padding(
              padding: EdgeInsets.only(left: 16.0, top: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('By email: support@[YourAppName].com'), // IMPORTANT: Update
                  SizedBox(height: 4),
                  Text('By phone: +91 98765 43210'), // IMPORTANT: Update
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
