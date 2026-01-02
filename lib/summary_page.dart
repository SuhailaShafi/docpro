import 'package:flutter/material.dart';

class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome to Your Dashboard!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),

          // Overview Card 1: Patients Registered
          _buildSummaryCard(
            icon: Icons.people_alt,
            iconColor: Colors.blue.shade700,
            title: 'Total Patients',
            value: '1,250',
            description: 'New patients this month: 75',
            backgroundColor: Colors.blue.shade50,
          ),
          const SizedBox(height: 16),

          // Overview Card 2: Appointments Booked
          _buildSummaryCard(
            icon: Icons.event_available,
            iconColor: Colors.green.shade700,
            title: 'Appointments',
            value: '580',
            description: 'Upcoming this week: 30',
            backgroundColor: Colors.green.shade50,
          ),
          const SizedBox(height: 16),

          // Overview Card 3: Earnings
          _buildSummaryCard(
            icon: Icons.attach_money,
            iconColor: Colors.purple.shade700,
            title: 'Total Earnings',
            value: '₹1,50,000', // Changed to Rupees
            description: 'This month: ₹25,000', // Changed to Rupees
            backgroundColor: Colors.purple.shade50,
          ),
          const SizedBox(height: 24),

          // Recent Activity Section
          const Text(
            'Recent Activity',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          _buildActivityItem(
            'New Patient Registration',
            'John Doe registered today.',
            '5 mins ago',
          ),
          _buildActivityItem(
            'Appointment Booked',
            'Dr. Smith - Jul 10, 2025',
            '1 hour ago',
          ),
          _buildActivityItem(
            'Story Published',
            'Maria\'s Victory Over Diabetes',
            'Yesterday',
          ),
          // Add more activity items as needed

          const SizedBox(height: 24),

          // Quick Links/Actions
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10.0, // horizontal space between children
            runSpacing: 10.0, // vertical space between lines
            children: [
              _buildQuickActionButton('Add New Patient', Icons.person_add),
              _buildQuickActionButton('Schedule Appointment', Icons.event_note),
              _buildQuickActionButton('View Reports', Icons.assessment),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String description,
    required Color backgroundColor,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(icon, size: 40, color: iconColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(String activity, String details, String time) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8.0),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.grey, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity,
                    style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
                  ),
                  Text(
                    details,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            Text(
              time,
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(String label, IconData icon) {
    return ActionChip(
      avatar: Icon(icon, color: Colors.teal),
      label: Text(label),
      onPressed: () {
        print('Quick action: $label tapped!');
        // TODO: Implement quick action logic (e.g., navigate to relevant page)
      },
      backgroundColor: Colors.teal.shade50,
      labelStyle: const TextStyle(color: Colors.teal),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.teal.shade200),
      ),
    );
  }
}
