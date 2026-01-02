import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:docpro/services/auth_service.dart'; // Import AuthService
import 'package:docpro/renew_subscription_page.dart'; // Import the renewal page
import 'models/question_model.dart';
import 'package:docpro/answer_question.dart';

// --- THEME COLORS ---
const Color kPrimaryColor = Color(0xFF022FA7);
const Color kSubtleTextColor = Colors.black54;

class PendingQuestionsPage extends StatefulWidget {
  const PendingQuestionsPage({super.key});

  @override
  State<PendingQuestionsPage> createState() => _PendingQuestionsPageState();
}

class _PendingQuestionsPageState extends State<PendingQuestionsPage> {
  // --- MODIFIED: Use a Future variable for the entire page state ---
  late Future<List<Question>> _pageDataFuture;

  @override
  void initState() {
    super.initState();
    // --- MODIFIED: The future now depends on the status check ---
    _pageDataFuture = _checkStatusAndFetchQuestions();
  }

  // --- NEW: A single function to handle the entire loading process ---
  Future<List<Question>> _checkStatusAndFetchQuestions() async {
    // 1. Check the doctor's status first.
    final user = AuthService.instance.currentUser;
    if (user == null) {
      throw Exception("You are not logged in.");
    }

    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/check_doctor_status.php');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userId': user.id}),
    );

    final decoded = jsonDecode(response.body);

    if (decoded['status'] != 'success') {
      throw Exception(decoded['message'] ?? 'Failed to check profile status.');
    }

    final bool isVerified = decoded['isVerified'];
    final bool isSubscriptionActive = decoded['isSubscriptionActive'];

    // 2. If not verified or subscription is inactive, throw a specific error.
    if (!isVerified) {
      throw Exception('Your profile is pending verification by the AMD Support.');
    }
    if (!isSubscriptionActive) {
      throw Exception('Your subscription has expired. Please renew to answer questions.');
    }

    // 3. If everything is OK, proceed to fetch the pending questions.
    return _fetchPendingQuestions();
  }

  /// Fetches the list of pending questions. This is now only called if the status check succeeds.
  Future<List<Question>> _fetchPendingQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final doctorId = prefs.getInt('userId');
    if (doctorId == null) {
      throw Exception('Doctor ID not found. Please log in again.');
    }
    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_pending_questions.php?doctor_id=$doctorId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Question.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load questions (Status code: ${response.statusCode})');
    }
  }

  /// Refreshes the page by re-running the status check and fetch logic.
  Future<void> _refreshPage() async {
    setState(() {
      _pageDataFuture = _checkStatusAndFetchQuestions();
    });
  }

  /// Navigates to the AnswerQuestionPage and refreshes if an answer was submitted.
  Future<void> _navigateToAnswerPage(Question question) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => AnswerQuestionPage(question: question)),
    );
    if (result == true && mounted) {
      _refreshPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Pending Questions', style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: kPrimaryColor,
        elevation: 1,
      ),
      body: FutureBuilder<List<Question>>(
        future: _pageDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          // --- MODIFIED: Handle our custom errors for verification/subscription ---
          else if (snapshot.hasError) {
            return _buildStatusMessageWidget(snapshot.error.toString());
          }
          else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshPage,
              child: ListView(
                children: [
                  SizedBox(height: MediaQuery.of(context).size.height * 0.2),
                  const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle_outline, size: 80, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('All caught up!', style: TextStyle(fontSize: 20, color: kSubtleTextColor)),
                        Text('There are no pending questions.', style: TextStyle(fontSize: 16, color: Colors.grey)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
          else {
            final questions = snapshot.data!;
            return RefreshIndicator(
              onRefresh: _refreshPage,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: questions.length,
                itemBuilder: (context, index) => _buildQuestionCard(questions[index]),
              ),
            );
          }
        },
      ),
    );
  }

  // --- NEW: A widget to show the status message (Not Verified or Expired) ---
  Widget _buildStatusMessageWidget(String errorMessage) {
    final bool isExpired = errorMessage.toLowerCase().contains('expired');
    final icon = isExpired ? Icons.credit_card_off_rounded : Icons.hourglass_empty_rounded;
    final title = isExpired ? 'Subscription Expired' : 'Profile Not Verified';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0 * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(title, style: GoogleFonts.lato(fontSize: 22, fontWeight: FontWeight.bold, color: kPrimaryColor), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(errorMessage.replaceFirst("Exception: ", ""), style: GoogleFonts.lato(fontSize: 16, color: Colors.grey[600]), textAlign: TextAlign.center),
            const SizedBox(height: 32),
            if (isExpired)
              ElevatedButton.icon(
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Renew Subscription'),
                onPressed: () async {
                  final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const RenewSubscriptionPage()));
                  if (result == true && mounted) {
                    _refreshPage();
                  }
                },
                style: ElevatedButton.styleFrom(foregroundColor: Colors.white, backgroundColor: kPrimaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              )
            else
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Status'),
                onPressed: _refreshPage,
                style: ElevatedButton.styleFrom(foregroundColor: kPrimaryColor, backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: kPrimaryColor))),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(Question question) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question.questionText, maxLines: 3, overflow: TextOverflow.ellipsis, style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w600, height: 1.4)),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(avatar: const Icon(Icons.category_outlined, size: 16), label: Text(question.category, style: const TextStyle(fontSize: 12)), visualDensity: VisualDensity.compact),
                Text('Asked on: ${DateFormat.yMMMd().format(question.createdAt)}', style: GoogleFonts.lato(fontSize: 12, color: kSubtleTextColor)),
              ],
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: () => _navigateToAnswerPage(question),
                icon: const Icon(Icons.reply_rounded, size: 18),
                label: const Text('Reply'),
                style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}