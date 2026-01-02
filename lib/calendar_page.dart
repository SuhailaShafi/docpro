import 'package:flutter/material.dart';

// Define the new color palette (copied for consistency from home_page.dart)
const Color kPrimaryColor = Color(0xFF022FA7); // Dark Blue
const Color kSecondaryColor = Color(0xFF4AE8C4); // Mint/Light Teal
const Color kBackgroundColor = Color(0xFFFFFFFF); // White
const Color kDarkTextColor = Colors.black87; // Keeping dark for readability on white backgrounds

class CalendarPage extends StatelessWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor, // Set scaffold background
      appBar: AppBar(
        title: const Text(
          'Calendar',
          style: TextStyle(color: kDarkTextColor), // AppBar title color
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kDarkTextColor), // Back button color
          onPressed: () {
            Navigator.pop(context); // Go back to the previous page
          },
        ),
        backgroundColor: kBackgroundColor, // AppBar background color
        elevation: 0, // No shadow under AppBar
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.calendar_month, // Calendar icon
              size: 100,
              color: kPrimaryColor, // Calendar icon color
            ),
            const SizedBox(height: 20),
            const Text(
              'Your Calendar Will Appear Here',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kDarkTextColor), // Text color
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              'This is where you can view and manage your appointments and events.',
              style: TextStyle(fontSize: 16, color: Colors.grey[700]), // Keeping grey for descriptive text
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            // Placeholder for a full calendar widget (e.g., TableCalendar or Syncfusion Calendar)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                color: kSecondaryColor.withOpacity(0.1), // Light version of secondary color
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kSecondaryColor.withOpacity(0.5)), // Border color using secondary
              ),
              child: const Column(
                children: [
                  Text(
                    'Upcoming Events:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryColor), // Header for events
                  ),
                  SizedBox(height: 10),
                  Text(
                    '• June 26, 2025: Meeting with Dr. Smith (10:00 AM)\n'
                        '• July 1, 2025: Patient Follow-up (2:00 PM)',
                    style: TextStyle(fontSize: 14, color: kDarkTextColor), // Event text color
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
