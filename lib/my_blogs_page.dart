// lib/my_blogs_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'models/blog_post.dart'; // Import the model
import 'blog_detail_page.dart'; // Import the detail page
import 'package:docpro/blog_page.dart';
class MyBlogsPage extends StatefulWidget {
  final int doctorId;
  const MyBlogsPage({super.key, required this.doctorId});

  @override
  State<MyBlogsPage> createState() => _MyBlogsPageState();
}

class _MyBlogsPageState extends State<MyBlogsPage> {
  late Future<List<BlogPost>> _blogsFuture;

  @override
  void initState() {
    super.initState();
    _blogsFuture = _fetchBlogs();
  }

  Future<List<BlogPost>> _fetchBlogs() async {
    final response = await http.post(
      Uri.parse('https://receptionist.askmydok.com/app_backend/get_doctor_blogs.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'doctor_id': widget.doctorId}),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded['status'] == 'success') {
        final List<dynamic> data = decoded['data'];
        return data.map((json) => BlogPost.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load blogs: ${decoded['message']}');
      }
    } else {
      throw Exception('Failed to connect to the server.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Blog Posts'),
      ),
      body: FutureBuilder<List<BlogPost>>(
        future: _blogsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text(
                'You have not written any blogs yet.',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          final blogs = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: blogs.length,
            itemBuilder: (context, index) {
              final blog = blogs[index];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => BlogDetailPage(blogPost: blog)),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Blog Image
                      if (blog.imageUrl != null)
                        Image.network(
                          blog.imageUrl!,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          // Loading and error builders for better UX
                          loadingBuilder: (context, child, progress) {
                            return progress == null ? child : const Center(child: CircularProgressIndicator());
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.broken_image, size: 180, color: Colors.grey);
                          },
                        ),
                      // Blog Title and Date
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              blog.title,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              blog.createdAt,
                              style: const TextStyle(color: Colors.grey, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      // Optional: Add a FloatingActionButton to create a new blog
      floatingActionButton: FloatingActionButton(
        onPressed: () {
           Navigator.push(
                context,
                MaterialPageRoute(
                   builder: (context) => DoctorBlogAddingPage(),
                 ),
           );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}