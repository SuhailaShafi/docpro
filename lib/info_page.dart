import 'package:flutter/material.dart';

// Define the new color palette (copied for consistency)
const Color kPrimaryColor = Color(0xFF022FA7); // Dark Blue
const Color kSecondaryColor = Color(0xFF4AE8C4); // Mint/Light Teal
const Color kBackgroundColor = Color(0xFFFFFFFF); // White
const Color kDarkTextColor = Colors.black87; // Keeping dark for readability on white backgrounds

class InfoPage extends StatelessWidget {
  final String doctorName;
  final String specialty;
  final String address;

  const InfoPage({
    super.key,
    required this.doctorName,
    required this.specialty,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor, // Set scaffold background
      appBar: AppBar(
        title: Text(
          doctorName,
          style: const TextStyle(color: kDarkTextColor), // AppBar title color
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kDarkTextColor), // Back button color
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        backgroundColor: kBackgroundColor, // AppBar background color
        elevation: 0, // No shadow under AppBar
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: kSecondaryColor.withOpacity(0.2), // Light background for avatar
                  borderRadius: BorderRadius.circular(60), // Circular avatar
                  border: Border.all(color: kPrimaryColor, width: 2), // Border color using primary
                ),
                child: Icon(
                  Icons.person_pin,
                  size: 80,
                  color: kPrimaryColor, // Icon color
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                doctorName,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: kDarkTextColor, // Doctor name color
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Center(
              child: Text(
                specialty,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[700], // Keeping grey for consistency
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            _buildInfoTile(Icons.location_on, 'Clinic Address', address),
            _buildInfoTile(Icons.phone, 'Contact Number', '+91 98765 43210'),
            _buildInfoTile(Icons.email, 'Email', 'contact@${doctorName.toLowerCase().replaceAll(' ', '')}.com'),
            _buildInfoTile(Icons.access_time, 'Working Hours', 'Mon - Fri, 9:00 AM - 5:00 PM'),
            _buildInfoTile(Icons.star, 'Experience', '15+ Years'),
            _buildInfoTile(Icons.school, 'Education', 'MBBS, MD (Cardiology)'),
            _buildInfoTile(Icons.verified, 'Registrations', 'MCI, IMA'),
            const SizedBox(height: 30),
            const Text(
              'About Doctor:',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: kDarkTextColor, // Header text color
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${doctorName} is a highly experienced ${specialty.toLowerCase()} with a passion for patient care. '
                  'They believe in a holistic approach to health and are dedicated to providing personalized '
                  'treatment plans. With over 15 years in the field, ${doctorName} has helped countless '
                  'patients achieve better health outcomes and lead fulfilling lives.',
              style: TextStyle(fontSize: 16, color: Colors.grey[800], height: 1.5), // Keeping grey for body text
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                  print('Book Appointment with ${doctorName}');
                  // TODO: Navigate to appointment booking page for this doctor
                  Navigator.pop(context); // Go back for now, or navigate to a dedicated booking page
                },
                icon: const Icon(Icons.event),
                label: const Text('Book Appointment', style: TextStyle(fontSize: 18)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor, // Button background color
                  foregroundColor: kBackgroundColor, // Button text/icon color
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 5,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kPrimaryColor, size: 24), // Icon color
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800], // Keeping grey for consistency
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700], // Keeping grey for consistency
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
