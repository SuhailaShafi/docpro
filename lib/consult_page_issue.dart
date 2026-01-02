import 'package:flutter/material.dart';
import 'other_problem_page.dart';

const Color primaryBlue = Color(0xFF022FA7);
const Color lightBlueGradient = Color(0xFF3250C8);
const Color buttonGreen = Color(0xFF4AE9C5);

class ConsultPage extends StatelessWidget {
  const ConsultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> problems = [
      "Having issue with Profile ?",
      "Payments ?",
      "App not responding",
      "Unable to login",
      "Consultation summary missing",
      "Incorrect patient info",
      "Prescription not uploading",
      "Blog is not uploading ",
    ];

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryBlue, lightBlueGradient],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
          ),
        ),
        title: const Text(
          "Consult Support",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF0F2F5),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Select the problem you're facing:",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryBlue),
          ),
          const SizedBox(height: 20),
          ...problems.map((problem) => _buildProblemCard(problem)).toList(),
          const SizedBox(height: 30),
          Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text("Other Problem", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const OtherProblemPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProblemCard(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: primaryBlue.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
        color: Colors.white,
      ),
      child: Text(text, style: const TextStyle(fontSize: 16, color: Colors.black87)),
    );
  }
}
