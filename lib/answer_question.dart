import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

// Import the centralized data models and services.
import 'models/question_model.dart';
import 'services/auth_service.dart';


const Color kPrimaryColor = Color(0xFF022FA7);
const Color kSubtleTextColor = Colors.black54;


class AnswerQuestionPage extends StatefulWidget {
  final Question question;
  const AnswerQuestionPage({super.key, required this.question});

  @override
  State<AnswerQuestionPage> createState() => _AnswerQuestionPageState();
}

class _AnswerQuestionPageState extends State<AnswerQuestionPage> {
  final _formKey = GlobalKey<FormState>();
  final _answerController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  /// Submits the doctor's answer to the backend.
  Future<void> _submitAnswer() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    // <<< THIS IS THE ONLY LINE THAT NEEDS TO BE CHANGED >>>
    // Point the URL to the correct file we have been editing.
    final url = Uri.parse('https://receptionist.askmydok.com/app_backend/answered_questions.php');

    try {
      final user = AuthService.instance.currentUser;
      if (user == null) {
        _showSnackBar('You must be logged in to submit an answer.', isError: true);
        setState(() => _isLoading = false);
        return;
      }

      // Your payload is correct. It sends the data as strings.
      final payload = {
        'question_id': widget.question.id.toString(),
        'doctor_id': user.id.toString(),
        'answer': _answerController.text,
      };

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(payload),
      );

      final responseData = jsonDecode(response.body);

      if (!mounted) return;

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        _showSnackBar('Answer submitted successfully!', isError: false);
        Navigator.pop(context, true);
      } else {
        throw Exception(responseData['message'] ?? 'Failed to submit answer.');
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Error: ${e.toString().replaceAll("Exception: ", "")}', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Helper function to show a SnackBar.
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.redAccent : Colors.green,
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text('Answer Question', style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: kPrimaryColor,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("Patient's Question"),
            _buildQuestionCard(),
            const SizedBox(height: 24),

            _buildSectionHeader("Your Answer"),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildAnswerField(),
                  const SizedBox(height: 24),
                  _buildSubmitButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI HELPER WIDGETS ---

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryColor),
      ),
    );
  }

  Widget _buildQuestionCard() {
    return Card(
      elevation: 0,
      color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.blue.shade100),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          widget.question.questionText,
          style: GoogleFonts.lato(fontSize: 16, height: 1.5),
        ),
      ),
    );
  }

  Widget _buildAnswerField() {
    return TextFormField(
      controller: _answerController,
      decoration: InputDecoration(
        labelText: 'Detailed Answer',
        hintText: 'Provide a clear and helpful answer...',
        alignLabelWithHint: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      maxLines: 10,
      textCapitalization: TextCapitalization.sentences,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please provide an answer';
        }
        if (value.trim().length < 20) {
          return 'Answer must be at least 20 characters long.';
        }
        return null;
      },
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _submitAnswer,
        icon: _isLoading
            ? const SizedBox.shrink()
            : const Icon(Icons.send_rounded),
        label: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text('Submit Answer', style: TextStyle(fontSize: 18)),
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
        ),
      ),
    );
  }
}