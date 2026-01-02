
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:docpro/profile.dart';
import 'package:docpro/appointments_page.dart';
import 'package:docpro/other_problem_page.dart';
import 'package:docpro/my_blogs_page.dart';
import 'package:docpro/answers.dart';
import 'package:docpro/doctor_notifications_page.dart';
import 'package:docpro/logout.dart';

// --- Color Palette ---
const Color kPrimaryColor = Color(0xFF022FA7);
const Color kSecondaryColor = Color(0xFF4AE8C4);
const Color kBackgroundColor = Colors.white;
const Color kDarkTextColor = Colors.black87;

class HomeDrawerPage extends StatefulWidget {
  const HomeDrawerPage({super.key});

  @override
  State<HomeDrawerPage> createState() => _HomeDrawerPageState();
}

class _HomeDrawerPageState extends State<HomeDrawerPage> {
  // --- State variables ---
  String? _userName;
  String? _userEmail;
  String? _profilePictureUrl;
  int? _userId;
  bool _isLoading = true;
  int _unreadCount = 0; // State for the notification count

  @override
  void initState() {
    super.initState();
    _loadUserDataAndNotifications();
  }

  Future<void> _loadUserDataAndNotifications() async {
    await _loadUserData();
    if (_userId != null) {
      _fetchUnreadCount();
    }
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _userName = prefs.getString('userName') ?? 'Doctor';
        _userEmail = prefs.getString('userEmail') ?? 'no-email@provided.com';
        _profilePictureUrl = prefs.getString('profilePictureUrl');
        _userId = prefs.getInt('userId');
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchUnreadCount() async {
    if (_userId == null) return;
    try {
      final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_doctor_unread_count.php');
      final response = await http.post(url, headers: {'Content-Type': 'application/json'}, body: jsonEncode({'doctorId': _userId}));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && mounted) {
          setState(() => _unreadCount = data['unread_count']);
        }
      }
    } catch (e) {
      // Silently fail
    }
  }

  // ... inside _HomeDrawerPageState in HomeDrawerPage.dart

  Future<void> _logout() async {
    // 1. Show a confirmation dialog and wait for the user's choice.
    // We specify `<bool>` to make it clear what type of value we expect back.
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Logout', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    // 2. Check if the user tapped the "Logout" button.
    // The `?? false` handles cases where the dialog is dismissed (e.g., by tapping outside).
    if (confirm == true) {
      // 3. If confirmed, navigate to the LogoutPage.
      // It's good practice to check if the widget is still in the tree before navigating.
      if (!mounted) return;

      // First, close the drawer itself.
      Navigator.pop(context);
      // Then, push the LogoutPage, which will handle the rest of the logout logic.
      Navigator.push(context, MaterialPageRoute(builder: (context) => LogoutPage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: kBackgroundColor,
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: const BoxDecoration(color: kPrimaryColor),
            child: _isLoading ? _buildLoadingHeader() : _buildHeaderContent(),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined, color: kDarkTextColor),
            title: const Text('Home'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.person_outline, color: kDarkTextColor),
            title: const Text('My Profile'),
            onTap: () async {
              Navigator.pop(context);
              await Navigator.push(context, MaterialPageRoute(builder: (context) => const DoctorProfilePage()));
              _loadUserData();
            },
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today_outlined, color: kDarkTextColor),
            title: const Text('Appointments'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AppointmentsPage()));
            },
          ),
          // --- NEW NOTIFICATIONS TILE ---
          ListTile(
            leading: const Icon(Icons.notifications_outlined, color: kDarkTextColor),
            title: const Text('My Notifications'),
            trailing: _unreadCount > 0
                ? Chip(
              label: Text(_unreadCount.toString(), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              backgroundColor: Colors.redAccent,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
              visualDensity: VisualDensity.compact,
            )
                : null,
            onTap: () async {
              Navigator.pop(context);
              if (_userId != null) {
                await Navigator.push(context, MaterialPageRoute(builder: (context) => DoctorNotificationsPage(doctorId: _userId!)));
                // After returning, refresh the count
                _fetchUnreadCount();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not load user ID.')));
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.article_outlined, color: kDarkTextColor),
            title: const Text('My Blogs'),
            onTap: () {
              Navigator.pop(context);
              if (_userId != null) {
                Navigator.push(context, MaterialPageRoute(builder: (context) => MyBlogsPage(doctorId: _userId!)));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not load user ID.')));
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.question_answer_outlined, color: kDarkTextColor),
            title: const Text('My Answers'),
            onTap: () {
              Navigator.pop(context);
              if (_userId != null) {
                Navigator.push(context, MaterialPageRoute(builder: (context) => MyAnswersPage(doctorId: _userId!)));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not load your ID.')));
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.help_outline, color: kDarkTextColor),
            title: const Text('Report an Issue'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const OtherProblemPage()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
  Widget _buildHeaderContent() {
    // ... (rest of your file is unchanged) ...
    final initials = _userName != null && _userName!.isNotEmpty
        ? _userName!.split(' ').map((e) => e[0]).take(2).join()
        : 'D';

    final imageUrl = _profilePictureUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: kSecondaryColor,
          backgroundImage: imageUrl != null && imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
          child: (imageUrl == null || imageUrl.isEmpty)
              ? Text(
            initials.toUpperCase(),
            style: const TextStyle(fontSize: 24, color: kPrimaryColor, fontWeight: FontWeight.bold),
          )
              : null,
        ),
        const SizedBox(height: 10),
        Text(
          _userName ?? 'Doctor',
          style: const TextStyle(color: kBackgroundColor, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          _userEmail ?? '',
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildLoadingHeader() {
    // ... (rest of your file is unchanged) ...
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        const CircleAvatar(radius: 30, backgroundColor: Colors.white24),
        const SizedBox(height: 10),
        Container(width: 150, height: 20, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
        const SizedBox(height: 8),
        Container(width: 200, height: 14, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
      ],
    );
  }
}