// lib/other_problem_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:docpro/services/auth_service.dart'; // Assuming you have this service
import 'package:flutter/foundation.dart';

const Color primaryBlue = Color(0xFF022FA7);
const Color lightBlueGradient = Color(0xFF3250C8);
const Color buttonGreen = Color(0xFF4AE9C5);

class OtherProblemPage extends StatefulWidget {
  const OtherProblemPage({super.key});

  @override
  State<OtherProblemPage> createState() => _OtherProblemPageState();
}

class _OtherProblemPageState extends State<OtherProblemPage> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  Future<void> _submit() async {
    // Hide keyboard
    FocusScope.of(context).unfocus();

    final message = _controller.text.trim();
    if (message.isEmpty) {
      _showSnackBar('Please describe your problem before submitting.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Get current user details from your AuthService
      final user = AuthService.instance.currentUser;
      if (user == null) {
        _showSnackBar('You must be logged in to submit a report.', isError: true);
        return;
      }

      final response = await http.post(
        Uri.parse("https://receptionist.askmydok.com/app_backend/send_issue_email.php"),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'user_id': user.id.toString(),
          'user_email': user.email,
          'issue_message': message,
        }),
      ).timeout(const Duration(seconds: 20));

      if (!mounted) return;

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        _showSnackBar('Your problem has been submitted successfully.', isError: false);
        _controller.clear();
      } else {
        _showSnackBar(responseData['message'] ?? 'An unknown error occurred.', isError: true);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Submission Error: $e");
      }
      _showSnackBar('Failed to connect to the server. Please check your connection.', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade600,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryBlue, lightBlueGradient],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          "Describe Your Problem",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF0F2F5),
      body: SingleChildScrollView( // Added to prevent overflow with keyboard
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Write about the issue you are facing:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText: "Please provide as much detail as possible...",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                style: const TextStyle(color: Colors.black87, fontSize: 16),
              ),
              const SizedBox(height: 24),
              Center(
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonGreen,
                      foregroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: primaryBlue)
                        : const Text(
                      "Submit Report",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}