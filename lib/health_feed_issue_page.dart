import 'package:flutter/material.dart';

const Color primaryBlue = Color(0xFF022FA7);
const Color lightBlueGradient = Color(0xFF3250C8);
const Color buttonGreen = Color(0xFF4AE9C5);

class HealthFeedIssuePage extends StatelessWidget {
  const HealthFeedIssuePage({super.key});

  final List<Map<String, String>> issues = const [
    {
      "title": "Content Not Loading",
      "description": "The health feed articles or videos fail to load.",
      "icon": "🛑"
    },
    {
      "title": "Incorrect Information",
      "description": "Health tips or articles have misleading data.",
      "icon": "⚠"
    },
    {
      "title": "App Crashes on Scroll",
      "description": "App crashes when scrolling through the feed.",
      "icon": "💥"
    },
    {
      "title": "Ad Pop-ups",
      "description": "Too many ads interrupting health feed reading.",
      "icon": "📢"
    },
    {
      "title": "Audio/Video Not Playing",
      "description": "Multimedia files in the health feed do not play.",
      "icon": "🎬"
    },
    {
      "title": "Missing images",
      "description": "Thumbnails or images are not appearing in the feed.",
      "icon": "🖼"
    },
    {
      "title": "Language Issue",
      "description": "The feed is shown in the wrong language.",
      "icon": "🌐"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryBlue, lightBlueGradient],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
          ),
        ),
        title: const Text(
          'Health Feed Issues',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF0F2F5),
      body: ListView.builder(
        padding: const EdgeInsets.all(20.0),
        itemCount: issues.length,
        itemBuilder: (context, index) {
          final issue = issues[index];
          return _buildIssueCard(issue['icon']!, issue['title']!, issue['description']!);
        },
      ),
    );
  }

  Widget _buildIssueCard(String icon, String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
        border: Border.all(color: primaryBlue.withOpacity(0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            icon,
            style: const TextStyle(fontSize: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryBlue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      // Add issue reporting logic here
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 5,
                    ),
                    child: const Text(
                      'Report Issue',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}