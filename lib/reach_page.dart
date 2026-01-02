// lib/reach_page.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// --- Define the color palette from your HomePage ---
const Color kPrimaryColor = Color(0xFF022FA7); // Dark Blue
const Color kSecondaryColor = Color(0xFF4AE8C4); // Mint/Light Teal
const Color kBackgroundColor = Color(0xFFFFFFFF); // White
const Color kDarkTextColor = Colors.black87;
const Color kSubtleTextColor = Colors.black54;

class ReachPage extends StatelessWidget {
  const ReachPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 1,
        shadowColor: Colors.grey.withOpacity(0.3),
        iconTheme: const IconThemeData(color: kDarkTextColor),
        title: Text(
          'My Reach',
          style: GoogleFonts.lato(
            color: kPrimaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with a summary
            Text(
              'Performance this month',
              style: GoogleFonts.lato(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kDarkTextColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'A summary of your profile views, consultations, and patient feedback.',
              style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor),
            ),
            const SizedBox(height: 24),

            // Key Metric Cards
            Row(
              children: [
                Expanded(child: _buildStatCard(Icons.visibility, 'Profile Views', '1,280', Colors.blue)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard(Icons.chat_bubble, 'Consults', '74', Colors.green)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatCard(Icons.star_rate_rounded, 'Avg. Rating', '4.9/5', Colors.orange)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard(Icons.people, 'New Patients', '12', Colors.purple)),
              ],
            ),
            const SizedBox(height: 32),

            // Weekly Activity Chart
            Text(
              'Weekly Consultation Activity',
              style: GoogleFonts.lato(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kDarkTextColor,
              ),
            ),
            const SizedBox(height: 16),
            _buildWeeklyChart(),
            const SizedBox(height: 32),

            // Detailed Info List
            Text(
              'More Insights',
              style: GoogleFonts.lato(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: kDarkTextColor,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              shadowColor: Colors.black.withOpacity(0.1),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  _buildInfoRow(Icons.thumb_up_alt_outlined, 'Positive Feedback', '32 new reviews this month'),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildInfoRow(Icons.search_off_outlined, 'Search Appearances', 'Ranked in top 5 for "Cardiologist"'),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String title, String value, Color color) {
    return Card(
      elevation: 2,
      shadowColor: color.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.lato(fontSize: 22, fontWeight: FontWeight.bold, color: kDarkTextColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyChart() {
    // NOTE: This is a SIMULATED chart. For a real app, use a package like 'fl_chart'.
    final List<double> weeklyData = [0.4, 0.8, 0.6, 0.9, 0.7, 0.5, 0.85];
    final List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Card(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(days.length, (index) {
            return _ChartBar(
              label: days[index],
              value: weeklyData[index],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, color: kPrimaryColor),
      title: Text(title, style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: GoogleFonts.lato()),
    );
  }
}

class _ChartBar extends StatelessWidget {
  final String label;
  final double value; // 0.0 to 1.0

  const _ChartBar({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 120 * value,
          width: 20,
          decoration: BoxDecoration(
            color: kSecondaryColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.bold, color: kSubtleTextColor),
        ),
      ],
    );
  }
}