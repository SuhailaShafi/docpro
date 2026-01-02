import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart'; // Add this import for date formatting
import 'package:docpro/models/answer_model.dart';

// --- NEW ENHANCED UI CONSTANTS ---
const Color kPrimaryColor = Color(0xFF022FA7); // A deep, professional blue
const Color kBackgroundColor = Color(0xFFF5F5F5); // A light grey background
const Color kFontColor = Color(0xFF333333); // Dark grey for text
const Color kSubtleFontColor = Colors.black54;

class MyAnswersPage extends StatefulWidget {
  final int doctorId;

  const MyAnswersPage({Key? key, required this.doctorId}) : super(key: key);

  @override
  _MyAnswersPageState createState() => _MyAnswersPageState();
}

class _MyAnswersPageState extends State<MyAnswersPage> {
  late Future<List<Answer>> _answersFuture;
  // Date formatter for a clean "Month Day, Year" format
  final DateFormat _dateFormatter = DateFormat('MMM d, yyyy');

  @override
  void initState() {
    super.initState();
    _answersFuture = _fetchDoctorAnswers();
  }

  Future<List<Answer>> _fetchDoctorAnswers() async {
    final String apiUrl = "https://receptionist.askmydok.com/app_backend/fetch_answers.php?doctor_id=${widget.doctorId}";
    try {
      final response = await http.get(Uri.parse(apiUrl));
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == 'success') {
          List<dynamic> data = jsonResponse['data'];
          return data.map((json) => Answer.fromJson(json)).toList();
        } else {
          throw Exception('API Error: ${jsonResponse['message']}');
        }
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch answers. Please check your connection.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor, // Use the new background color
      appBar: AppBar(
        title: const Text(
          'My Answers',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white, // White text for the title
          ),
        ),
        backgroundColor: kPrimaryColor, // Use the new primary dark blue color
        foregroundColor: Colors.white, // Sets the back arrow color to white
        elevation: 2.0,
      ),
      body: FutureBuilder<List<Answer>>(
        future: _answersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(kPrimaryColor),
              ),
            );
          }
          if (snapshot.hasError) {
            return _buildInfoMessage(
              icon: Icons.error_outline,
              color: Colors.red,
              message: snapshot.error.toString().replaceAll("Exception: ", ""),
            );
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildInfoMessage(
              icon: Icons.question_answer_outlined,
              color: kSubtleFontColor,
              message: 'You have not answered any questions yet.',
            );
          }

          final answers = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
            itemCount: answers.length,
            itemBuilder: (context, index) {
              return _buildAnswerCard(answers[index]);
            },
          );
        },
      ),
    );
  }

  /// A widget to display for empty, error, or loading states.
  Widget _buildInfoMessage({required IconData icon, required Color color, required String message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: color),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: kSubtleFontColor),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a single, styled card for an answer.
  Widget _buildAnswerCard(Answer answer) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRichText("Q:- ", answer.questionText),
            const SizedBox(height: 12),
            _buildRichText("Ans:- ", answer.answerText),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12.0),
              child: Divider(),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  label: Text(
                    answer.category,
                    style: const TextStyle(color: kPrimaryColor, fontWeight: FontWeight.w500),
                  ),
                  backgroundColor: kPrimaryColor.withOpacity(0.1),
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                ),
                Text(
                  'Answered: ${_dateFormatter.format(answer.answeredAt.toLocal())}',
                  style: const TextStyle(
                    color: kSubtleFontColor,
                    fontSize: 12,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  /// Helper widget for creating styled "Q:" and "A:" text.
  Widget _buildRichText(String prefix, String content) {
    return Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 15, color: kFontColor, height: 1.4),
        children: [
          TextSpan(
            text: prefix,
            style: const TextStyle(fontWeight: FontWeight.bold, color: kPrimaryColor),
          ),
          TextSpan(text: content),
        ],
      ),
    );
  }
}