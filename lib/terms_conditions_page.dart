import 'package:flutter/material.dart';

class TermsAndConditionsPage extends StatelessWidget {
  const TermsAndConditionsPage({Key? key}) : super(key: key);

  // Define your custom colors (same as Privacy Policy and Appointment pages)
  static const Color amdBlue = Color(0xFF193C8D); // Deep, rich blue
  static const Color amdTeal = Color(0xFF21B6B2); // Vibrant teal
  static const Color amdWhite = Color(0xFFFFFFFF); // White background/text
  static const Color amdDarkGray = Color(0xFF8C8C8C); // Medium to dark gray

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms and Conditions'),
        backgroundColor: amdBlue, // AppBar background color
        foregroundColor: amdWhite, // AppBar text/icon color
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome to [Your App Name]!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: amdBlue, // Heading color
              ),
            ),
            SizedBox(height: 16),
            Text(
              'These terms and conditions ("Terms") govern your use of the [Your App Name] mobile application (the "App"). By accessing or using the App, you agree to be bound by these Terms.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              '1. Acceptance of Terms',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'By accessing and using this App, you accept and agree to be bound by the terms and provisions of this agreement. If you do not agree to abide by the above, please do not use this App.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              '2. Changes to Terms',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'We reserve the right to modify these Terms at any time. We will notify you of any changes by posting the new Terms on this page. Your continued use of the App after any such changes constitutes your acceptance of the new Terms.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              '3. Use of the App',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.only(left: 16.0, top: 4.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• Eligibility: You must be at least [Insert Minimum Age, e.g., 18] years old to use this App.',
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '• Account Responsibility: You are responsible for maintaining the confidentiality of your account information and for all activities that occur under your account.',
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '• Prohibited Conduct: You agree not to use the App for any unlawful purpose or in any way that could damage, disable, or impair the App.',
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            Text(
              '4. Appointment Booking',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'When booking appointments through the App, you agree to provide accurate and complete information. All bookings are subject to availability and confirmation. Cancellation policies may apply.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              '5. Intellectual Property',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'The App and its original content, features, and functionality are and will remain the exclusive property of [Your Company Name] and its licensors.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              '6. Disclaimer of Warranties',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'The App is provided on an "AS IS" and "AS AVAILABLE" basis. We make no representations or warranties of any kind, express or implied, as to the operation of the App or the information, content, materials, or products included on this App.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              '7. Limitation of Liability',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'In no event shall [Your Company Name], nor its directors, employees, partners, agents, suppliers, or affiliates, be liable for any indirect, incidental, special, consequential or punitive damages, including without limitation, loss of profits, data, use, goodwill, or other intangible losses, resulting from (i) your access to or use of or inability to access or use the App; (ii) any conduct or content of any third party on the App; (iii) any content obtained from the App; and (iv) unauthorized access, use or alteration of your transmissions or content, whether based on warranty, contract, tort (including negligence) or any other legal theory, whether or not we have been informed of the possibility of such damage, and even if a remedy set forth herein is found to have failed of its essential purpose.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              '8. Governing Law',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'These Terms shall be governed and construed in accordance with the laws of [Your Jurisdiction, e.g., India, or Uttarakhand, India] without regard to its conflict of law provisions.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 24),
            Text(
              '9. Contact Us',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: amdBlue,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'If you have any questions about these Terms, please contact us at:',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            Text(
              'Email: support@[YourAppName].com', // Replace with your actual support email
              style: TextStyle(fontSize: 16, color: amdBlue),
            ),
            Text(
              'Address: [Your Company Address, Dehradun, Uttarakhand, India]', // Replace with your actual address
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
            SizedBox(height: 40),
            // Important: Replace [Your App Name], [Your Company Name], [Insert Minimum Age],
            // and [Your Jurisdiction] with your actual details.
            // This is a GENERIC template and requires legal review to ensure
            // it accurately reflects your app's policies and complies with all
            // applicable laws and regulations. Consult legal counsel.
          ],
        ),
      ),
    );
  }
}