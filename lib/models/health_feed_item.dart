// lib/models/health_feed_item.dart

class HealthFeedItem {
  final String title;
  final String snippet;
  final String imageUrl;
  final String author;
  final String source;
  final DateTime publishDate;
  final int readTimeMinutes;

  HealthFeedItem({
    required this.title,
    required this.snippet,
    required this.imageUrl,
    required this.author,
    required this.source,
    required this.publishDate,
    required this.readTimeMinutes,
  });
}