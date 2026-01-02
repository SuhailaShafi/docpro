import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:docpro/services/auth_service.dart';
import 'package:docpro/edit.dart';
import 'package:google_fonts/google_fonts.dart'; // Import Google Fonts

class DoctorProfilePage extends StatefulWidget {
  const DoctorProfilePage({super.key});

  @override
  _DoctorProfilePageState createState() => _DoctorProfilePageState();
}

class _DoctorProfilePageState extends State<DoctorProfilePage> {
  bool _isLoading = true;
  String? _fetchError;
  static const kPrimaryColor = Color(0xFF0033A0);

  // Controllers (unchanged)
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController hospitalController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController degreeController = TextEditingController();
  final TextEditingController experienceController = TextEditingController();

  // State variables (unchanged)
  String? _selectedSpeciality;
  String? _profilePictureUrl;
  bool _isFeatured = false;
  String? _verifiedAt;
  List<dynamic> _educationList = [];
  List<dynamic> _registrationList = [];
  List<String> _specializationsList = [];
  List<String> _servicesList = [];
  List<String> _proceduresList = [];
  String _achievements = '';
  String _availabilityString = 'Not set';
  String? _subscriptionDueDate;

  final String _fetchUrl = "https://receptionist.askmydok.com/app_backend/get_doctor_profile.php";

  @override
  void initState() {
    super.initState();
    _fetchDoctorProfile();
  }

  @override
  void dispose() {
    nameController.dispose(); emailController.dispose(); phoneController.dispose();
    hospitalController.dispose(); cityController.dispose(); degreeController.dispose();
    experienceController.dispose();
    super.dispose();
  }

  Future<void> _fetchDoctorProfile() async {
    // Data fetching logic is unchanged
    if (!mounted) return;
    setState(() { _isLoading = true; _fetchError = null; });
    try {
      final user = AuthService.instance.currentUser;
      if (user == null) throw Exception("You are not logged in.");
      final response = await http.post(Uri.parse(_fetchUrl), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'userId': user.id}));
      if (!mounted) return;
      if (response.statusCode == 404) { throw Exception("Profile not found. Wait until it is verified."); }
      else if (response.statusCode != 200) { throw Exception("Failed to connect to the server. Status: ${response.statusCode}"); }
      final decoded = jsonDecode(response.body);
      if (decoded['status'] == 'success') {
        final prefs = await SharedPreferences.getInstance();
        setState(() {
          final data = decoded['data'];
          nameController.text = data['full_name'] ?? '';
          emailController.text = user.email;
          phoneController.text = data['phone_number'] ?? '';
          hospitalController.text = data['hospital_name'] ?? '';
          cityController.text = data['city'] ?? '';
          degreeController.text = data['degree'] ?? '';
          experienceController.text = data['experience']?.toString() ?? '';
          _selectedSpeciality = data['specialty'];
          _profilePictureUrl = data['profile_picture_url'];
          _isFeatured = data['is_featured'].toString() == '1';
          _verifiedAt = data['verified_at'];
          _educationList = jsonDecode(data['education'] ?? '[]');
          _registrationList = jsonDecode(data['registration'] ?? '[]');
          _specializationsList = List<String>.from(jsonDecode(data['specializations'] ?? '[]'));
          _servicesList = List<String>.from(jsonDecode(data['service'] ?? '[]'));
          _proceduresList = List<String>.from(jsonDecode(data['procedure'] ?? '[]'));
          _achievements = data['achievements'] ?? 'Not set';
          _availabilityString = _formatAvailability(data['availability']);
          _subscriptionDueDate = _formatDueDate(data['subscription_due_date']);
          prefs.setString('profilePictureUrl', _profilePictureUrl ?? '');
        });
      } else { throw Exception(decoded['message'] ?? 'Failed to load profile.'); }
    } catch (e) {
      if (!mounted) return;
      setState(() { _fetchError = "Could not load profile: ${e.toString().replaceFirst("Exception: ", "")}"; });
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  String _formatDueDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'Not Available';
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMMM d, yyyy').format(date);
    } catch (e) {
      return 'Invalid Date';
    }
  }

  String _formatAvailability(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) return 'Not set';
    try {
      final data = jsonDecode(jsonString);
      final days = List<String>.from(data['days'] ?? []).join(', ');
      final startTime = data['startTime'] ?? '';
      final endTime = data['endTime'] ?? '';
      if (days.isEmpty) return 'Not set';
      return "$days ($startTime - $endTime)";
    } catch (e) {
      return 'Invalid availability format';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // A slightly off-white background
      appBar: AppBar(
        title: Text('My Profile', style: GoogleFonts.lato()),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white,),
            tooltip: 'Edit Profile',
            onPressed: () async {
              final user = AuthService.instance.currentUser;
              if (user != null) {
                await Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfilePage(userId: user.id)));
                _fetchDoctorProfile();
              }
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: kPrimaryColor))
          : _fetchError != null
          ? Center(child: Padding(padding: const EdgeInsets.all(24.0), child: Text(_fetchError!, style: const TextStyle(color: Colors.red, fontSize: 16), textAlign: TextAlign.center)))
          : RefreshIndicator(
        onRefresh: _fetchDoctorProfile,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            if (_verifiedAt == null) _buildVerificationStatusBanner(),
            _buildProfileHeader(),
            const SizedBox(height: 20),
            _buildInfoCard(),
            if(_educationList.isNotEmpty) _buildSectionCard("Education", _educationList.map((item) => ListTile(leading: const Icon(Icons.school_outlined, color: kPrimaryColor), title: Text(item['degree'] ?? '', style: GoogleFonts.lato()), subtitle: Text("${item['college'] ?? ''}, ${item['year'] ?? ''}", style: GoogleFonts.lato()),)).toList()),
            if(_registrationList.isNotEmpty) _buildSectionCard("Registrations", _registrationList.map((item) => ListTile(leading: const Icon(Icons.badge_outlined, color: kPrimaryColor), title: Text(item['council'] ?? '', style: GoogleFonts.lato()), subtitle: Text("Reg No: ${item['number'] ?? ''}, Year: ${item['year'] ?? ''}", style: GoogleFonts.lato()),)).toList()),
            if(_specializationsList.isNotEmpty) _buildSectionCard("Specializations", [_buildChipList(_specializationsList)]),
            if(_servicesList.isNotEmpty) _buildSectionCard("Services Offered", [_buildChipList(_servicesList)]),
            if(_proceduresList.isNotEmpty) _buildSectionCard("Procedures Performed", [_buildChipList(_proceduresList)]),
            _buildSectionCard("Availability", [ListTile(leading: const Icon(Icons.access_time_filled_outlined, color: kPrimaryColor), title: Text("Weekly Schedule", style: GoogleFonts.lato()), subtitle: Text(_availabilityString, style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87)),)]),
            _buildSectionCard("Achievements & Awards", [Padding(padding: const EdgeInsets.all(16.0), child: Text(_achievements.isNotEmpty ? _achievements : 'Not set', style: GoogleFonts.lato(height: 1.5)))]),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationStatusBanner() {
    return Container(
      padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(color: Colors.orange.shade100, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.orange.shade300)),
      child: Row(children: [
        Icon(Icons.hourglass_top_rounded, color: Colors.orange.shade800),
        const SizedBox(width: 12),
        Expanded(child: Text("Your profile is pending verification and is not yet visible to patients.", style: GoogleFonts.lato(color: Colors.orange.shade900, fontWeight: FontWeight.w500))),
      ]),
    );
  }

  Widget _buildProfileHeader() {
    return Card(
      elevation: 4, shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(children: [
          CircleAvatar(
            radius: 45, backgroundColor: Colors.grey[200],
            backgroundImage: _profilePictureUrl != null && _profilePictureUrl!.isNotEmpty ? NetworkImage(_profilePictureUrl!) : null,
            child: _profilePictureUrl == null || _profilePictureUrl!.isEmpty ? const Icon(Icons.person, size: 50, color: Colors.grey) : null,
          ),
          const SizedBox(width: 20),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(nameController.text.isEmpty ? "Doctor Name" : nameController.text, style: GoogleFonts.lato(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
            const SizedBox(height: 8),
            Text(_selectedSpeciality ?? 'Speciality Not Set', style: GoogleFonts.lato(fontSize: 16, color: Colors.grey.shade700)),
            const SizedBox(height: 12),
            Wrap(spacing: 8.0, runSpacing: 4.0, children: [
              if (_verifiedAt != null) _buildStatusChip("Verified", Icons.verified, Colors.green.shade700),
              if (_isFeatured) _buildStatusChip("Featured", Icons.star, Colors.orange.shade700),
            ]),
          ])),
        ]),
      ),
    );
  }

  // --- MODIFIED: This card now uses the new _buildDetailRow widget ---
  Widget _buildInfoCard() {
    return Card(
      elevation: 4, shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Contact & Professional Details', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryColor)),
          const Divider(height: 24, thickness: 0.5),
          _buildDetailRow(Icons.school_outlined, "Primary Degree", degreeController.text),
          _buildDetailRow(Icons.work_history_outlined, "Experience", experienceController.text.isNotEmpty ? "${experienceController.text} years" : null),
          _buildDetailRow(Icons.event_available_outlined, "Subscription Due", _subscriptionDueDate),
          _buildDetailRow(Icons.email_outlined, "Email", emailController.text),
          _buildDetailRow(Icons.phone_outlined, "Phone", phoneController.text),
          _buildDetailRow(Icons.local_hospital_outlined, "Hospital", hospitalController.text),
          _buildDetailRow(Icons.location_city, "City", cityController.text),
        ]),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Card(
      elevation: 4, shadowColor: Colors.black.withOpacity(0.1),
      margin: const EdgeInsets.only(top: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: kPrimaryColor)),
          const Divider(height: 24, thickness: 0.5),
          ...children,
        ]),
      ),
    );
  }

  Widget _buildChipList(List<String> items) {
    if (items.isEmpty) return const Text('Not set');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Wrap(
        spacing: 8.0, runSpacing: 6.0,
        children: items.map((item) => Chip(
          label: Text(item, style: GoogleFonts.lato()),
          backgroundColor: kPrimaryColor.withOpacity(0.1),
          side: BorderSide(color: kPrimaryColor.withOpacity(0.2)),
        )).toList(),
      ),
    );
  }

  // --- NEW: A robust widget for displaying detail rows. This is the main fix. ---
  Widget _buildDetailRow(IconData icon, String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey.shade600, size: 22),
          const SizedBox(width: 16),
          Text(
            label,
            style: GoogleFonts.lato(fontSize: 16, color: Colors.grey.shade700),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value != null && value.isNotEmpty ? value : 'Not set',
              textAlign: TextAlign.end,
              softWrap: true,
              style: GoogleFonts.lato(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, IconData icon, Color color) {
    return Chip(
      avatar: Icon(icon, color: color, size: 18),
      label: Text(label, style: GoogleFonts.lato(color: color, fontWeight: FontWeight.bold)),
      backgroundColor: color.withOpacity(0.12),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: StadiumBorder(side: BorderSide(color: color.withOpacity(0.2))),
    );
  }
}