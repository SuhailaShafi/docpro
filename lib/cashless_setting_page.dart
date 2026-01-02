import 'package:flutter/material.dart';

class CashlessSettingPage extends StatelessWidget {
  const CashlessSettingPage({Key? key}) : super(key: key);

  // Define your custom colors (consistent with other pages)
  static const Color amdBlue = Color(0xFF193C8D); // Deep, rich blue
  static const Color amdTeal = Color(0xFF21B6B2); // Vibrant teal
  static const Color amdWhite = Color(0xFFFFFFFF); // White background/text
  static const Color amdDarkGray = Color(0xFF8C8C8C); // Medium to dark gray

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cashless Setting'),
        backgroundColor: amdBlue, // AppBar background color
        foregroundColor: amdWhite, // AppBar text/icon color
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Embrace Convenience: Go Cashless',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Our app supports secure and convenient cashless payment options for your services. Learn how to set up and benefit from digital transactions.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 30),

            // --- Topic 1: Benefits of Cashless Payments ---
            Text(
              '1. Benefits of Going Cashless',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdTeal, // Using teal for article headings
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Cashless transactions offer numerous advantages, making your payment experience smoother and more secure.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Padding(
              padding: EdgeInsets.only(left: 16.0, top: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• Convenience: Pay anytime, anywhere, directly from your device.'),
                  SizedBox(height: 4),
                  Text('• Security: Reduced risk of theft or loss of physical cash.'),
                  SizedBox(height: 4),
                  Text('• Trackability: Easily monitor your spending with digital records.'),
                  SizedBox(height: 4),
                  Text('• Hygiene: Avoid physical contact with cash.'),
                ],
              ),
            ),
            SizedBox(height: 30),

            // --- Topic 2: Linking Your Payment Accounts ---
            Text(
              '2. How to Link Your Payment Accounts',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdTeal,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'To enable cashless payments, you can link your preferred digital payment methods securely within our app. (Note: Actual linking functionality would integrate with payment gateways).',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Padding(
              padding: EdgeInsets.only(left: 16.0, top: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• Navigate to the "Payment Settings" in your profile.'),
                  SizedBox(height: 4),
                  Text('• Choose your preferred payment method (e.g., UPI, credit/debit card, digital wallet).'),
                  SizedBox(height: 4),
                  Text('• Follow the on-screen instructions to securely link your account.'),
                  SizedBox(height: 4),
                  Text('• Your details are encrypted for your safety.'),
                ],
              ),
            ),
            SizedBox(height: 30),

            // --- Topic 3: Security Measures ---
            Text(
              '3. Ensuring Your Payment Security',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdTeal,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'We prioritize the security of your financial transactions. Here are some measures taken and tips for users:',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Padding(
              padding: EdgeInsets.only(left: 16.0, top: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• End-to-end encryption for all transactions.'),
                  SizedBox(height: 4),
                  Text('• Compliance with industry-standard security protocols.'),
                  SizedBox(height: 4),
                  Text('• Always use strong, unique passwords for your payment accounts.'),
                  SizedBox(height: 4),
                  Text('• Enable two-factor authentication (2FA) where available.'),
                  SizedBox(height: 4),
                  Text('• Report any suspicious activity immediately.'),
                ],
              ),
            ),
            SizedBox(height: 30),

            // --- Disclaimer ---
            Text(
              'Disclaimer:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'This page provides general information about cashless payments. Actual payment functionalities, linked services, and specific security features depend on the payment gateways and service providers integrated with the app. Always refer to the terms and conditions of your payment service provider.',
              style: TextStyle(fontSize: 14, color: Colors.black54, fontStyle: FontStyle.italic),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}