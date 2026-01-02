// lib/models/blog_post.dart

class BlogPost {
  final int id;
  final String title;
  final String content;
  final String? imageUrl;
  final String createdAt;

  BlogPost({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.createdAt,
  });

  factory BlogPost.fromJson(Map<String, dynamic> json) {
    return BlogPost(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      imageUrl: json['image_url'],
      createdAt: json['created_at_formatted'] ?? 'N/A',
    );
  }
}