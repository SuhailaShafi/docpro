import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:docpro/models/patient_model.dart';
import 'package:docpro/services/auth_service.dart';
import 'package:flutter/foundation.dart';
// --- Define the color palette ---
const Color kPrimaryColor = Color(0xFF022FA7);
const Color kSecondaryColor = Color(0xFF4AE8C4);
const Color kBackgroundColor = Color(0xFFFFFFFF);
const Color kDarkTextColor = Colors.black87;
const Color kSubtleTextColor = Colors.black54;

class PatientPage extends StatefulWidget {
  const PatientPage({super.key});

  @override
  State<PatientPage> createState() => _PatientPageState();
}

class _PatientPageState extends State<PatientPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Patient> _allPatients = [];
  List<Patient> _filteredPatients = [];
  bool _isLoading = true;
  String? _fetchError;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchConfirmedPatients();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchConfirmedPatients() async {
    // Ensure the widget is still active before updating the UI.
    if (!mounted) return;

    // 1. Start the loading process and clear any previous errors.
    setState(() {
      _isLoading = true;
      _fetchError = null;
    });

    try {
      // --- THE FIX: Add the "Guard Clause" to safely get the user ---
      final user = AuthService.instance.currentUser;
      if (user == null) {
        // If the user is not logged in, we cannot proceed.
        // This throws an error that will be caught and displayed by the catch block.
        throw Exception("You are not logged in. Please log in again to view patients.");
      }
      // --- End of the fix ---

      // 2. If we are here, it's safe to use user.id.
      final int currentDoctorId = user.id;
      final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_confirmed_patients.php?doctor_id=$currentDoctorId');

      // 3. Make the API call.
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      // Check if the widget is still mounted after the network call.
      if (!mounted) return;

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        // 4. Update the state with the fetched data on success.
        setState(() {
          _allPatients = data.map((json) => Patient.fromJson(json)).toList();
          _filteredPatients = _allPatients;
          // No need to set _isLoading or _fetchError here; the 'finally' block handles it.
        });
      } else {
        // Handle server-side errors (e.g., 404, 500).
        throw Exception('Failed to load patients (Status Code: ${response.statusCode})');
      }
    } catch (e) {
      // 5. Catch any error from the 'try' block and set the error message.
      if (kDebugMode) {
        print("Error fetching patients: $e");
      }
      if (mounted) {
        setState(() {
          _fetchError = "Could not fetch patients. Pull to try again.";
        });
      }
    } finally {
      // 6. This ALWAYS runs, ensuring the loading spinner is turned off.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      if (_searchQuery.isEmpty) {
        _filteredPatients = _allPatients;
      } else {
        _filteredPatients = _allPatients
            .where((patient) =>
        patient.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            patient.patientId.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 1,
        shadowColor: Colors.grey.withOpacity(0.3),
        iconTheme: const IconThemeData(color: kDarkTextColor),
        title: Text(
          'Upcoming Patients', // Title is now more accurate
          style: GoogleFonts.lato(color: kPrimaryColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: _buildPatientList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Navigate to Add New Patient / Appointment screen
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Navigate to create appointment screen...')),
          );
        },
        backgroundColor: kPrimaryColor,
        foregroundColor: kBackgroundColor,
        tooltip: 'New Appointment',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildPatientList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_fetchError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Text(_fetchError!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
        ),
      );
    }
    if (_filteredPatients.isEmpty) {
      return _buildEmptyState();
    }

    // --- THIS IS THE KEY CHANGE ---
    // Wrap the ListView in a RefreshIndicator
    return RefreshIndicator(
      onRefresh: _fetchConfirmedPatients, // This function is called when you pull down
      color: kPrimaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        itemCount: _filteredPatients.length,
        itemBuilder: (context, index) {
          return _PatientCard(patient: _filteredPatients[index]);
        },
      ),
    );
  }

  //...(The rest of your code, _buildSearchBar, _buildEmptyState, _PatientCard, remains the same)...

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: kBackgroundColor,
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by name or patient ID...',
          prefixIcon: const Icon(Icons.search, color: kSubtleTextColor),
          filled: true,
          fillColor: Colors.grey[100],
          contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30.0),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_search, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
              _searchQuery.isEmpty ? 'You have no upcoming appointments.' : 'No patients match your search.',
              style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor)
          ),
        ],
      ),
    );
  }
}

class _PatientCard extends StatelessWidget {
  final Patient patient;
  const _PatientCard({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Opening details for ${patient.name}...')),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: NetworkImage(patient.imageUrl),
                onBackgroundImageError: (exception, stackTrace) {
                  if (kDebugMode) {
                    print('Error loading image: $exception');
                  }
                },
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      style: GoogleFonts.lato(fontSize: 17, fontWeight: FontWeight.bold, color: kDarkTextColor),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      // Changed to be more descriptive of an upcoming appointment
                      'Appointment: ${DateFormat.yMMMd().add_jm().format(patient.lastVisit)}',
                      style: GoogleFonts.lato(fontSize: 13, color: kSubtleTextColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      patient.primaryConcern,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.lato(fontSize: 13, color: kSubtleTextColor, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: kSubtleTextColor),
            ],
          ),
        ),
      ),
    );
  }
}