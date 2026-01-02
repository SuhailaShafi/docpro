import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:docpro/services/auth_service.dart'; // Import AuthService
import 'package:docpro/renew_subscription_page.dart'; // Import the renewal page

// Your App's Constants
const kPrimaryColor = Color(0xFF0033A0);
const kAccentColor = Color(0xFF3AE6C4);
const kTextColor = Color(0xFF003366);
const kCardColor = Colors.white;
const kBackgroundColor = Color(0xFFF4F7FF);
const kDefaultPadding = 16.0;

class DoctorBlogAddingPage extends StatefulWidget {
  const DoctorBlogAddingPage({Key? key}) : super(key: key);

  @override
  State<DoctorBlogAddingPage> createState() => _DoctorBlogAddingPageState();
}

class _DoctorBlogAddingPageState extends State<DoctorBlogAddingPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // Backend Communication State
  bool _isLoading = false;
  final String _apiUrl = "https://receptionist.askmydok.com/app_backend/add_blog.php";

  // --- MODIFIED: Add state variables for the new status check ---
  bool _isCheckingStatus = true;
  bool _isVerified = false;
  bool _isSubscriptionActive = false;
  String _statusMessage = '';
  String? _statusCheckError;


  @override
  void initState() {
    super.initState();
    // --- MODIFIED: Start by checking status ---
    _checkDoctorStatus();
  }

  // --- NEW: This function calls your check_doctor_status.php script ---
  Future<void> _checkDoctorStatus() async {
    if (!mounted) return;
    setState(() {
      _isCheckingStatus = true;
      _statusCheckError = null;
    });

    try {
      final user = AuthService.instance.currentUser;
      if (user == null) throw Exception("You are not logged in.");

      final url = Uri.parse('https://receptionist.askmydok.com/app_backend/check_doctor_status.php');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': user.id}),
      );

      if (!mounted) return;
      final decoded = jsonDecode(response.body);

      if (decoded['status'] == 'success') {
        setState(() {
          _isVerified = decoded['isVerified'];
          _isSubscriptionActive = decoded['isSubscriptionActive'];
          _statusMessage = decoded['message'];
          _isCheckingStatus = false;
        });
      } else {
        throw Exception(decoded['message'] ?? 'Failed to check profile status.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _statusCheckError = e.toString().replaceFirst("Exception: ", "");
          _isCheckingStatus = false;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _selectedImage = File(pickedFile.path));
    }
  }

  Future<void> _submitBlog() async {
    // This function remains unchanged
    final String title = _titleController.text.trim();
    final String content = _contentController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Blog title cannot be empty.'), backgroundColor: Colors.red, behavior: SnackBarBehavior.floating));
      return;
    }
    if (mounted) setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt('userId');
      if (userId == null) throw Exception('User is not logged in.');
      var request = http.MultipartRequest('POST', Uri.parse(_apiUrl));
      request.fields['doctorId'] = userId.toString();
      request.fields['title'] = title;
      request.fields['content'] = content;
      if (_selectedImage != null) {
        request.files.add(await http.MultipartFile.fromPath('image', _selectedImage!.path));
      }
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final responseData = jsonDecode(responseBody);
      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(responseData['message'] ?? 'Blog submitted successfully!'), backgroundColor: kPrimaryColor, behavior: SnackBarBehavior.floating));
        _titleController.clear();
        _contentController.clear();
        if (mounted) setState(() => _selectedImage = null);
      } else {
        String errorMessage = responseData['message'] ?? 'Failed to submit blog.';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('An error occurred: ${e.toString()}'), backgroundColor: Colors.redAccent, behavior: SnackBarBehavior.floating));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text('Add New Blog Post', style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
        backgroundColor: kPrimaryColor,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      // --- MODIFIED: The body now depends on the verification status ---
      body: _buildBodyContent(),
    );
  }

  // --- NEW: Logic to decide which widget to show based on status ---
  Widget _buildBodyContent() {
    if (_isCheckingStatus) {
      return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(), SizedBox(height: 16), Text("Checking your account status...")]));
    }
    if (_statusCheckError != null) {
      return Center(child: Padding(padding: const EdgeInsets.all(24.0), child: Text("Error: $_statusCheckError", textAlign: TextAlign.center, style: const TextStyle(color: Colors.red, fontSize: 16))));
    }
    if (_isVerified && _isSubscriptionActive) {
      // If active, show the blog creation form
      return _buildBlogForm();
    } else {
      // Otherwise, show the status message
      return _buildStatusMessageWidget();
    }
  }

  // --- NEW: A widget to display the status message (Not Verified or Expired) ---
  Widget _buildStatusMessageWidget() {
    final bool isExpired = _isVerified && !_isSubscriptionActive;
    final icon = isExpired ? Icons.credit_card_off_rounded : Icons.hourglass_empty_rounded;
    final title = isExpired ? 'Subscription Expired' : 'Profile Not Verified';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(title, style: GoogleFonts.lato(fontSize: 22, fontWeight: FontWeight.bold, color: kTextColor), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(_statusMessage, style: GoogleFonts.lato(fontSize: 16, color: Colors.grey[600]), textAlign: TextAlign.center),
            const SizedBox(height: 32),
            if (isExpired)
              ElevatedButton.icon(
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Renew Subscription'),
                onPressed: () async {
                  final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const RenewSubscriptionPage()));
                  if (result == true && mounted) {
                    _checkDoctorStatus();
                  }
                },
                style: ElevatedButton.styleFrom(foregroundColor: Colors.white, backgroundColor: kPrimaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              )
            else
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Status'),
                onPressed: _checkDoctorStatus,
                style: ElevatedButton.styleFrom(foregroundColor: kPrimaryColor, backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: kPrimaryColor))),
              ),
          ],
        ),
      ),
    );
  }

  // --- NEW: Extracted the original body into its own widget for clarity ---
  Widget _buildBlogForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(kDefaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Create Your Blog Post', style: GoogleFonts.lato(fontSize: 24, fontWeight: FontWeight.bold, color: kPrimaryColor)),
          const SizedBox(height: 8),
          Text('Share your insights and knowledge with your audience.', style: GoogleFonts.lato(fontSize: 16, color: Colors.black87, height: 1.4)),
          const SizedBox(height: kDefaultPadding * 1.5),
          _buildInputField(controller: _titleController, hintText: 'Enter blog title (Required)', labelText: 'Blog Title', icon: Icons.title_rounded),
          const SizedBox(height: kDefaultPadding),
          _buildInputField(controller: _contentController, hintText: 'Write your blog content here...', labelText: 'Blog Content', icon: Icons.article_rounded, maxLines: 10, keyboardType: TextInputType.multiline),
          const SizedBox(height: kDefaultPadding),
          Container(
            padding: const EdgeInsets.all(kDefaultPadding),
            decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Add an Image', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: kTextColor)),
                const SizedBox(height: 12),
                Center(
                  child: _selectedImage != null
                      ? Column(
                    children: [
                      ClipRRect(borderRadius: BorderRadius.circular(8.0), child: Image.file(_selectedImage!, height: 200, fit: BoxFit.cover, width: double.infinity)),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(onPressed: _pickImage, icon: const Icon(Icons.change_circle_rounded), label: Text('Change Image', style: GoogleFonts.lato()), style: ElevatedButton.styleFrom(backgroundColor: kAccentColor, foregroundColor: kPrimaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)))),
                      TextButton(onPressed: () => setState(() => _selectedImage = null), child: Text('Remove Image', style: GoogleFonts.lato(color: Colors.red))),
                    ],
                  )
                      : ElevatedButton.icon(onPressed: _pickImage, icon: const Icon(Icons.add_photo_alternate_rounded), label: Text('Select Image', style: GoogleFonts.lato()), style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
                ),
              ],
            ),
          ),
          const SizedBox(height: kDefaultPadding * 2),
          SizedBox(
            width: double.infinity,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: kPrimaryColor))
                : ElevatedButton.icon(
              onPressed: _submitBlog,
              icon: const Icon(Icons.send_rounded),
              label: Text('Publish Blog Post', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(backgroundColor: kAccentColor, foregroundColor: kPrimaryColor, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ),
          const SizedBox(height: kDefaultPadding),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller, required String hintText, required String labelText,
    required IconData icon, int? maxLines = 1, TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(color: kCardColor, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: kDefaultPadding / 2),
        child: TextFormField(
          controller: controller, maxLines: maxLines, keyboardType: keyboardType,
          style: GoogleFonts.lato(color: Colors.black),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: kPrimaryColor),
            hintText: hintText, labelText: labelText,
            hintStyle: GoogleFonts.lato(color: Colors.grey[500]),
            labelStyle: GoogleFonts.lato(color: kPrimaryColor),
            border: InputBorder.none, focusedBorder: InputBorder.none, enabledBorder: InputBorder.none,
            errorBorder: InputBorder.none, disabledBorder: InputBorder.none,
          ),
        ),
      ),
    );
  }
}