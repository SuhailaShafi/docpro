// lib/blog_detail_page.dart

import 'package:flutter/material.dart';
import 'models/blog_post.dart';

class BlogDetailPage extends StatelessWidget {
  final BlogPost blogPost;

  const BlogDetailPage({super.key, required this.blogPost});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(blogPost.title, style: const TextStyle(shadows: [Shadow(color: Colors.black, blurRadius: 8)])),
              background: blogPost.imageUrl != null
                  ? Image.network(
                blogPost.imageUrl!,
                fit: BoxFit.cover,
                color: Colors.black.withOpacity(0.4), // Apply a dark overlay for text readability
                colorBlendMode: BlendMode.darken,
              )
                  : Container(color: Colors.grey),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                      const SizedBox(width: 8),
                      Text(
                        'Published on ${blogPost.createdAt}',
                        style: const TextStyle(fontSize: 14, color: Colors.grey, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  Text(
                    blogPost.content,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}