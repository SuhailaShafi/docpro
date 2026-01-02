// lib/home_page.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- Local Page Imports (ensure all paths are correct for your project) ---
import 'package:docpro/home_drawer_page.dart';
import 'package:docpro/other_problem_page.dart';
import 'package:docpro/blog_page.dart';
import 'package:docpro/earning_page.dart';
import 'package:docpro/profile.dart';
import 'package:docpro/pending_questions.dart';
import 'package:docpro/appointments_page.dart';
import 'package:docpro/create_slots_page.dart';
import 'package:docpro/receptionist_access_page.dart';

// --- Color Palette ---
const Color kPrimaryColor = Color(0xFF022FA7); // Dark Blue
const Color kSecondaryColor = Color(0xFF4AE8C4); // Mint/Light Teal
const Color kBackgroundColor = Color(0xFFF5F7FA); // Light grey background
const Color kDarkTextColor = Colors.black87;
const Color kCardColor = Colors.white;

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _userName;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? 'Doctor';
      _isLoading = false;
    });
  }

  // --- Navigation Handlers ---
  void _onAppointmentsTap() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const AppointmentsPage()));
  }

  void _onProfileTap() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => DoctorProfilePage()));
  }

  void _onEarningsTap() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const EarningsPage()));
  }

  void _onBlogTap() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const DoctorBlogAddingPage()));
  }

  void _onAnswerQuestionsTap() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const PendingQuestionsPage()));
  }

  void _onCreateSlotsTap() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const SetAvailabilityPage()));
  }

  void _onReceptionistTap() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const ReceptionistAccessPage()));
  }

  void _onHelpTap() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => const OtherProblemPage()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 0,
        leading: Builder(
          builder: (BuildContext context) {
            return IconButton(
              icon: const Icon(Icons.menu, color: kDarkTextColor),
              onPressed: () => Scaffold.of(context).openDrawer(),
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            );
          },
        ),
        title: const Text(
          '            AskMyDok',
          style: TextStyle(
            color: kPrimaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: kDarkTextColor),
            onPressed: _onHelpTap,
            tooltip: 'Help',
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const HomeDrawerPage(),
      body: _AppsTabView(
        isLoading: _isLoading,
        userName: _userName,
        onProfileTap: _onProfileTap,
        onEarningsTap: _onEarningsTap,
        onAppointmentsTap: _onAppointmentsTap,
        onBlogTap: _onBlogTap,
        onAnswerQuestionsTap: _onAnswerQuestionsTap,
        onCreateSlotsTap: _onCreateSlotsTap,
        onReceptionistTap: _onReceptionistTap,
      ),
    );
  }
}

class _AppsTabView extends StatelessWidget {
  final bool isLoading;
  final String? userName;
  final VoidCallback onProfileTap;
  final VoidCallback onEarningsTap;
  final VoidCallback onAppointmentsTap;
  final VoidCallback onBlogTap;
  final VoidCallback onAnswerQuestionsTap;
  final VoidCallback onCreateSlotsTap;
  final VoidCallback onReceptionistTap;

  const _AppsTabView({
    required this.isLoading,
    required this.userName,
    required this.onProfileTap,
    required this.onEarningsTap,
    required this.onAppointmentsTap,
    required this.onBlogTap,
    required this.onAnswerQuestionsTap,
    required this.onCreateSlotsTap,
    required this.onReceptionistTap,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> secondaryItems = [
      {'icon': 'assets/icon/profile_icon.png', 'label': 'Profiles', 'onTap': onProfileTap},
      {'icon': 'assets/icon/earnings_icon.png', 'label': 'Earnings', 'onTap': onEarningsTap},
      {'icon': 'assets/icon/patients_icon.png', 'label': 'Blog', 'onTap': onBlogTap},
      {'icon': 'assets/icon/answer_question_icon.png', 'label': 'Answer Questions', 'onTap': onAnswerQuestionsTap},
      {'icon': 'assets/icon/notifications_icon.png', 'label': 'Create Slots', 'onTap': onCreateSlotsTap},
      {'icon': 'assets/icon/consult_icon.png', 'label': 'Receptionist', 'onTap': onReceptionistTap},
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      children: [
        const SizedBox(height: 16),
        _buildWelcomeHeader(isLoading: isLoading, name: userName),
        const SizedBox(height: 24),
        _buildPrimaryActionCard(context, onAppointmentsTap),
        const SizedBox(height: 24),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16.0,
            mainAxisSpacing: 16.0,
            childAspectRatio: 1.2,
          ),
          itemCount: secondaryItems.length,
          itemBuilder: (context, index) {
            return _buildFeatureCard(
              iconPath: secondaryItems[index]['icon'],
              label: secondaryItems[index]['label'],
              onTap: secondaryItems[index]['onTap'],
            );
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildWelcomeHeader({required bool isLoading, required String? name}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome Back,',
          style: TextStyle(fontSize: 22, color: Colors.grey[600]),
        ),
        if (isLoading)
          Container(
            margin: const EdgeInsets.only(top: 4.0),
            width: 150,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
          )
        else
          Text(
            'Dr. ${name ?? 'Doctor'}',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kDarkTextColor),
          ),
      ],
    );
  }

  Widget _buildPrimaryActionCard(BuildContext context, VoidCallback onTap) {
    return Card(
      color: kPrimaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
      shadowColor: kPrimaryColor.withOpacity(0.4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Image.asset('assets/icon/appointments_icon.png', height: 48, width: 48),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Appointments',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'View Requests',
                      style: TextStyle(fontSize: 14, color: kSecondaryColor),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({required String iconPath, required String label, required VoidCallback onTap}) {
    return Card(
      color: kCardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.05),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: kPrimaryColor.withOpacity(0.1),
                child: Image.asset(iconPath, height: 28, width: 28),
              ),
              const Spacer(),
              Text(
                label,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kDarkTextColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
