import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

// --- Data Model for a Notification ---
class DoctorNotification {
  final String title;
  final String message;
  final DateTime createdAt;
  DoctorNotification({required this.title, required this.message, required this.createdAt});
  factory DoctorNotification.fromJson(Map<String, dynamic> json) {
    return DoctorNotification(
      title: json['title'] ?? 'No Title',
      message: json['message'] ?? 'No Content',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class DoctorNotificationsPage extends StatefulWidget {
  final int doctorId;
  const DoctorNotificationsPage({super.key, required this.doctorId});

  @override
  State<DoctorNotificationsPage> createState() => _DoctorNotificationsPageState();
}

class _DoctorNotificationsPageState extends State<DoctorNotificationsPage> {
  late Future<List<DoctorNotification>> _notificationsFuture;

  @override
  void initState() {
    super.initState();
    _notificationsFuture = _fetchNotifications();
    _markNotificationsAsRead();
  }

  Future<List<DoctorNotification>> _fetchNotifications() async {
    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_doctor_notifications.php');
    final response = await http.post(url, headers: {'Content-Type': 'application/json'}, body: jsonEncode({'doctorId': widget.doctorId}));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return (data['data'] as List).map((json) => DoctorNotification.fromJson(json)).toList();
      }
    }
    throw Exception('Failed to load notifications.');
  }

  Future<void> _markNotificationsAsRead() async {
    try {
      final url = Uri.parse('https://receptionist.askmydok.com/app_backend/mark_doctor_notifications_as_read.php');
      await http.post(url, headers: {'Content-Type': 'application/json'}, body: jsonEncode({'doctorId': widget.doctorId}));
    } catch (e) {
      // Silently fail, no need to bother user
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("My Notifications", style: GoogleFonts.lato()),
        backgroundColor: const Color(0xFF022FA7),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<DoctorNotification>>(
        future: _notificationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.red)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("You have no notifications."));
          }
          final notifications = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: ListTile(
                  leading: const Icon(Icons.notifications_active, color: Color(0xFF022FA7)),
                  title: Text(notification.title, style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(notification.message, style: GoogleFonts.lato()),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM d, yyyy  hh:mm a').format(notification.createdAt),
                        style: GoogleFonts.lato(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}