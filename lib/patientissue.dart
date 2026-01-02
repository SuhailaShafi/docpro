import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
class ReportAppIssuePage extends StatefulWidget {
  const ReportAppIssuePage({super.key});

  @override
  State<ReportAppIssuePage> createState() => _ReportAppIssuePageState();
}

class _ReportAppIssuePageState extends State<ReportAppIssuePage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedIssueType;
  final TextEditingController _issueTitleController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();

  // Updated List of Issue Types with simpler, patient-friendly terms and more service-related issues
  final List<String> _issueTypes = [
    'App is slow or freezing',
    'Cannot log in or sign up',
    'Problems booking appointments',
    'Difficulty finding doctors/services',
    'Something looks wrong (display issue)',
    'Feature suggestion / Idea',
    'Other problem with the app',
    'General feedback about the app',
    'Payment or billing issue',
    'Problem with appointment reminder/notification',
    'Cannot access my records/history',
    'Doctor\'s profile information is incorrect',
    'Trouble with video/teleconsultation',
    'Privacy or data concern',
    'Unclear instructions or confusing layout',
    'Need help using a specific feature',
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _issueTitleController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  void _submitReport() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your feedback has been submitted! Thank you.'),
          backgroundColor: Colors.green,
        ),
      );
      if (kDebugMode) {
        debugPrint('App Issue Report Submitted:');
      }
      if (kDebugMode) {
        debugPrint('Issue Type: ${_selectedIssueType}');
      }
      if (kDebugMode){
      debugPrint('Issue Title: ${_issueTitleController.text}');
      }
      if (kDebugMode){
      debugPrint('Details: ${_detailsController.text}');
      }

      _issueTitleController.clear();
      _detailsController.clear();
      setState(() {
        _selectedIssueType = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Define the new colors here for easier use
    const Color primaryBlue = Color(0xFF022FA7); // From rgba(2,47,167,255)
    // A slightly lighter shade for the gradient
    const Color lightBlueGradient = Color(0xFF3250C8); // A calculated lighter shade

    const Color buttonGreen = Color(0xFF4AE9C5); // From rgba(74,233,197,255)

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),

      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [primaryBlue, lightBlueGradient], // Applied new blue gradient
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
          ),
        ),
        title: const Text(
          'Report an App Issue',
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tell Us About Your Experience',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: primaryBlue, // Applied new blue
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Did you encounter a problem or have an idea to make the app better? Please tell us about it!',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 30),

              // Issue Type Dropdown
              DropdownButtonFormField<String>(
                value: _selectedIssueType,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'What kind of issue is it?',
                  labelStyle: const TextStyle(color: Colors.grey),
                  prefixIcon: Icon(Icons.category_outlined, color: primaryBlue), // Applied new blue
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryBlue, width: 2), // Applied new blue
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: _issueTypes.map((String type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(
                      type,
                      style: const TextStyle(overflow: TextOverflow.ellipsis),
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedIssueType = newValue;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please choose an issue type.';
                  }
                  return null;
                },
                style: const TextStyle(color: Colors.black87, fontSize: 16),
                icon: Icon(Icons.arrow_drop_down, color: primaryBlue), // Applied new blue
                dropdownColor: Colors.white,
              ),
              const SizedBox(height: 20),

              // Issue Title/Summary Field
              TextFormField(
                controller: _issueTitleController,
                decoration: InputDecoration(
                  labelText: 'Quick summary of the problem*',
                  labelStyle: const TextStyle(color: Colors.grey),
                  hintText: 'e.g., App crashes when I try to book',
                  prefixIcon: Icon(Icons.short_text, color: primaryBlue), // Applied new blue
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryBlue, width: 2), // Applied new blue
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                style: const TextStyle(color: Colors.black87, fontSize: 16),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please give a short summary.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Detailed Description
              TextFormField(
                controller: _detailsController,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: 'Tell us more about the issue*',
                  labelStyle: const TextStyle(color: Colors.grey),
                  hintText: 'Describe what you were doing, what happened, and what you expected.',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.grey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: primaryBlue, width: 2), // Applied new blue
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                style: const TextStyle(color: Colors.black87, fontSize: 16),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please provide more details.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              const Text(
                'For example, the date, time, and steps you took.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 30),

              // Submit Button
              Center(
                child: ElevatedButton(
                  onPressed: _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonGreen, // Applied new green button color
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    'Send Feedback',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
