// lib/health_feed_page.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart'; // For date formatting

// Import the model you just created. Adjust the path if necessary.
import 'package:docpro/models/health_feed_item.dart';

// --- Define the color palette from your HomePage ---
const Color kPrimaryColor = Color(0xFF022FA7); // Dark Blue
const Color kSecondaryColor = Color(0xFF4AE8C4); // Mint/Light Teal
const Color kBackgroundColor = Color(0xFFFFFFFF); // White
const Color kDarkTextColor = Colors.black87;
const Color kSubtleTextColor = Colors.black54;

class HealthFeedPage extends StatefulWidget {
  const HealthFeedPage({super.key});

  @override
  State<HealthFeedPage> createState() => _HealthFeedPageState();
}

class _HealthFeedPageState extends State<HealthFeedPage> {
  // --- Mock Data ---
  // In a real app, this data would be fetched from a CMS or API.
  final List<HealthFeedItem> _feedItems = [
    HealthFeedItem(
      title: 'New Study on AI in Diagnostics Shows Promising Results',
      snippet: 'Researchers have found that AI models can detect certain conditions with higher accuracy than traditional methods...',
      imageUrl: 'https://images.unsplash.com/photo-1579684385127-1ef15d508118?q=80&w=1780',
      author: 'Dr. Evelyn Reed',
      source: 'Journal of Medical Innovation',
      publishDate: DateTime.now().subtract(const Duration(days: 1)),
      readTimeMinutes: 5,
    ),
    HealthFeedItem(
      title: 'The Role of Gut Microbiome in Mental Health',
      snippet: 'A growing body of evidence connects gut health to neurological functions, opening new pathways for treating depression and anxiety.',
      imageUrl: 'https://images.unsplash.com/photo-1550507992-eb63ffee0847?q=80&w=2070',
      author: 'Dr. Ben Carter',
      source: 'Psychiatry Today',
      publishDate: DateTime.now().subtract(const Duration(days: 3)),
      readTimeMinutes: 8,
    ),
    HealthFeedItem(
      title: 'Telemedicine Best Practices: Post-Pandemic Era',
      snippet: 'How to maintain patient engagement and ensure quality of care in a virtual setting. Key takeaways from the annual health tech summit.',
      imageUrl: 'https://images.unsplash.com/photo-1584515933487-779824d29219?q=80&w=2070',
      author: 'Dr. Olivia Chen',
      source: 'AMD Health Blog',
      publishDate: DateTime.now().subtract(const Duration(days: 5)),
      readTimeMinutes: 6,
    ),
    HealthFeedItem(
      title: 'Advances in Cardiology: What\'s New in 2024',
      snippet: 'Exploring the latest minimally invasive surgical techniques and pharmacological treatments for heart disease.',
      imageUrl: 'https://images.unsplash.com/photo-1530026405182-2823631435e2?q=80&w=2070',
      author: 'Dr. Samuel Jones',
      source: 'Cardiology Review',
      publishDate: DateTime.now().subtract(const Duration(days: 10)),
      readTimeMinutes: 12,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 1,
        shadowColor: Colors.grey.withOpacity(0.3),
        iconTheme: const IconThemeData(color: kDarkTextColor),
        title: Text(
          'Health Feed',
          style: GoogleFonts.lato(
            color: kPrimaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        itemCount: _feedItems.length,
        itemBuilder: (context, index) {
          return _FeedItemCard(item: _feedItems[index]);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Placeholder for "Create New Post" functionality
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Navigate to Create Post screen...')),
          );
        },
        backgroundColor: kPrimaryColor,
        foregroundColor: kBackgroundColor,
        tooltip: 'Create Post',
        child: const Icon(Icons.add),
      ),
    );
  }
}

// A dedicated widget for a single Health Feed article card.
class _FeedItemCard extends StatelessWidget {
  final HealthFeedItem item;

  const _FeedItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 24.0),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias, // Ensures the image respects the rounded corners
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image header
          Image.network(
            item.imageUrl,
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author and Source
                Text(
                  '${item.author} • ${item.source}',
                  style: GoogleFonts.lato(
                    fontSize: 12,
                    color: kPrimaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                // Title
                Text(
                  item.title,
                  style: GoogleFonts.lato(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kDarkTextColor,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                // Snippet
                Text(
                  item.snippet,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.lato(
                    fontSize: 14,
                    color: kSubtleTextColor,
                    height: 1.5,
                  ),
                ),
                const Divider(height: 32),
                // Footer with metadata and action button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${DateFormat.yMMMd().format(item.publishDate)} • ${item.readTimeMinutes} min read',
                      style: GoogleFonts.lato(
                        fontSize: 12,
                        color: kSubtleTextColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () { /* Handle Read More action */ },
                      child: Text(
                        'Read More',
                        style: GoogleFonts.lato(
                          fontWeight: FontWeight.bold,
                          color: kPrimaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}