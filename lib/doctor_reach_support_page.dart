import 'package:flutter/material.dart';

const Color primaryBlue = Color(0xFF022FA7);
const Color lightBlueGradient = Color(0xFF3250C8);
const Color buttonGreen = Color(0xFF4AE9C5);

class DoctorReachSupportPage extends StatefulWidget {
  const DoctorReachSupportPage({Key? key}) : super(key: key);

  @override
  State<DoctorReachSupportPage> createState() => _DoctorReachSupportPageState();
}

class _DoctorReachSupportPageState extends State<DoctorReachSupportPage> {
  // --- State Variables ---
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _doctorNameController = TextEditingController(text: 'Dr. Aditya Dobliyal'); // Pre-filled
  String? _selectedCategory;
  bool _isLoading = false;

  // Categories relevant for reach and growth issues
  final List<String> _reachIssueCategories = [
    'Low Patient Bookings',
    'Poor Search Visibility',
    'Help with Patient Reviews',
    'Request Profile Analytics/Report',
    'Marketing & Promotion Inquiry',
    'Other Growth-Related Question'
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    _doctorNameController.dispose();
    super.dispose();
  }

  void _submitRequest() async {
    if (_isLoading) return;

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // --- Simulated API Call to the support/growth team ---
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thank you! Our support team will get in touch with you shortly.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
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
          'Reach & Growth Support',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'How can we help you grow?',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: primaryBlue),
              ),
              const SizedBox(height: 10),
              const Text(
                'Let us know your concerns about patient engagement or profile performance.',
                style: TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
              ),
              const SizedBox(height: 30),

              // --- Reporting Doctor (Read-only) ---
              TextFormField(
                controller: _doctorNameController,
                readOnly: true,
                decoration: _inputDecoration().copyWith(
                  labelText: 'Your Profile',
                  prefixIcon: const Icon(Icons.person, color: primaryBlue),
                  fillColor: Colors.white,
                  filled: true,
                ),
              ),
              const SizedBox(height: 20),

              // --- Reach Issue Category Dropdown ---
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                isExpanded: true,
                decoration: _inputDecoration().copyWith(
                  labelText: 'What is your main concern?',
                  prefixIcon: const Icon(Icons.trending_up, color: primaryBlue),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: _reachIssueCategories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
                validator: (value) => value == null ? 'Please select a concern' : null,
                style: const TextStyle(color: Colors.black87, fontSize: 16),
                icon: const Icon(Icons.arrow_drop_down, color: primaryBlue),
                dropdownColor: Colors.white,
              ),
              const SizedBox(height: 20),

              // --- Description Text Field ---
              TextFormField(
                controller: _descriptionController,
                decoration: _inputDecoration().copyWith(
                  labelText: 'Please describe your concern or question*',
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: Colors.white,
                ),
                maxLines: 5,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please provide more details.';
                  }
                  return null;
                },
                style: const TextStyle(color: Colors.black87, fontSize: 16),
              ),
              const SizedBox(height: 30),

              // --- Submit Button ---
              Center(
                child: ElevatedButton(
                  onPressed: _submitRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 5,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  )
                      : const Text(
                    'Request Support',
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

  // Reusable decoration for form fields
  InputDecoration _inputDecoration() {
    return InputDecoration(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.grey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryBlue, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}