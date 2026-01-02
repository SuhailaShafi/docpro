import 'package:flutter/material.dart';
import 'package:docpro/home_page.dart';

class PendingVerificationPage extends StatelessWidget {
  const PendingVerificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.hourglass_top_rounded, size: 90, color: Colors.orange.shade800),
              const SizedBox(height: 24),
              const Text(
                'Submission Received!',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF193C8D)),
              ),
              const SizedBox(height: 16),
              Text(
                'Your profile and documents have been submitted for verification. Our team will review your submission and you will be notified via email within 24-48 hours once your profile is approved and live.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade700, height: 1.5),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const HomePage()),
                          (route) => false, // This predicate removes all routes.
                    );
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF193C8D),
                      foregroundColor: Colors.white
                  ),
                  child: const Text('OK, GOT IT'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}