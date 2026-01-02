import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:docpro/models/appointment_model.dart';
import 'package:docpro/services/auth_service.dart';
import 'package:docpro/create_slots_page.dart';

// --- Colors and other setup remain the same ---
const Color kPrimaryColor = Color(0xFF022FA7);
const Color kBackgroundColor = Color(0xFFFFFFFF);
const Color kDarkTextColor = Colors.black87;
const Color kSubtleTextColor = Colors.black54;

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});
  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

// --- MODIFICATION: Added SingleTickerProviderStateMixin for the TabController ---
class _AppointmentsPageState extends State<AppointmentsPage> with SingleTickerProviderStateMixin {
  TabController? _tabController;
  final TextEditingController _searchController = TextEditingController();

  // --- MODIFICATION: Separate lists for upcoming and past appointments ---
  List<Appointment> _upcomingAppointments = [];
  List<Appointment> _pastAppointments = [];
  List<Appointment> _filteredUpcoming = [];
  List<Appointment> _filteredPast = [];

  bool _isLoading = true;
  String? _fetchError;
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchAppointments();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchAppointments() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _fetchError = null; });
    try {
      final user = AuthService.instance.currentUser;
      if (user == null) throw Exception("You are not logged in.");
      final url = Uri.parse('https://receptionist.askmydok.com/app_backend/get_confirmed_patients.php?doctor_id=${user.id}');
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      if (!mounted) return;

      if (response.statusCode == 200) {
        final dynamic decodedData = jsonDecode(response.body);
        if (decodedData is Map && decodedData.containsKey('error')) {
          throw Exception(decodedData['error']);
        }
        final List<dynamic> data = decodedData;
        final allFetched = data.map((json) => Appointment.fromJson(json)).toList();
        _processAndSplitAppointments(allFetched);
      } else {
        throw Exception('Server Error (Code: ${response.statusCode})');
      }
    } catch (e) {
      if (mounted) setState(() { _fetchError = e.toString().replaceAll("Exception: ", ""); });
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  // --- NEW METHOD: Splits fetched appointments into two lists ---
  void _processAndSplitAppointments(List<Appointment> allAppointments) {
    final now = DateTime.now();
    final upcoming = <Appointment>[];
    final past = <Appointment>[];

    for (var appt in allAppointments) {
      if (appt.appointmentDateTime.isAfter(now)) {
        upcoming.add(appt);
      } else {
        past.add(appt);
      }
    }

    // Sort past appointments to show the most recent first
    past.sort((a, b) => b.appointmentDateTime.compareTo(a.appointmentDateTime));

    setState(() {
      _upcomingAppointments = upcoming;
      _pastAppointments = past;
      _onSearchChanged(); // Apply current search query to new lists
    });
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
      _filteredUpcoming = _upcomingAppointments
          .where((appt) =>
      appt.patientName.toLowerCase().contains(_searchQuery) ||
          appt.patientId.toLowerCase().contains(_searchQuery))
          .toList();
      _filteredPast = _pastAppointments
          .where((appt) =>
      appt.patientName.toLowerCase().contains(_searchQuery) ||
          appt.patientId.toLowerCase().contains(_searchQuery))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAppointmentList(
            appointments: _filteredUpcoming,
            emptyMessage: _searchQuery.isEmpty ? 'You have no upcoming appointments.' : 'No upcoming appointments match your search.',
          ),
          _buildAppointmentList(
            appointments: _filteredPast,
            emptyMessage: _searchQuery.isEmpty ? 'No past appointments found in the last year.' : 'No past appointments match your search.',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SetAvailabilityPage())),
        backgroundColor: kPrimaryColor,
        foregroundColor: kBackgroundColor,
        tooltip: 'Set Availability',
        child: const Icon(Icons.event_available),
      ),
    );
  }

  AppBar _buildAppBar() {
    if (_isSearching) {
      return AppBar(
        backgroundColor: kPrimaryColor,
        leading: const Icon(Icons.search, color: Colors.white),
        title: TextField(
          controller: _searchController, autofocus: true, cursorColor: Colors.white,
          decoration: const InputDecoration(hintText: 'Search by patient name or ID...', border: InputBorder.none, hintStyle: TextStyle(color: Colors.white60)),
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        actions: [IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => setState(() { _isSearching = false; _searchController.clear(); }))],
      );
    }
    return AppBar(
      backgroundColor: kPrimaryColor,
      iconTheme: const IconThemeData(color: Colors.white),
      title: Text('My Appointments', style: GoogleFonts.lato(color: Colors.white, fontWeight: FontWeight.bold)),
      actions: [IconButton(icon: const Icon(Icons.search, color: Colors.white), onPressed: () => setState(() { _isSearching = true; }))],
      bottom: TabBar(
        controller: _tabController,
        indicatorColor: Colors.white,
        labelStyle: GoogleFonts.lato(fontWeight: FontWeight.bold),
        unselectedLabelStyle: GoogleFonts.lato(),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        tabs: const [
          Tab(text: 'UPCOMING'),
          Tab(text: 'PAST'),
        ],
      ),
    );
  }

  Widget _buildAppointmentList({required List<Appointment> appointments, required String emptyMessage}) {
    if (_isLoading) return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
    if (_fetchError != null) return _buildInfoMessage(icon: Icons.cloud_off, color: Colors.red, message: _fetchError!);
    if (appointments.isEmpty) return _buildInfoMessage(icon: Icons.calendar_today_outlined, color: kSubtleTextColor, message: emptyMessage);

    return RefreshIndicator(
      onRefresh: _fetchAppointments, color: kPrimaryColor,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 80),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          return _AppointmentCard(appointment: appointments[index]);
        },
      ),
    );
  }

  Widget _buildInfoMessage({required IconData icon, required Color color, required String message}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 60, color: color),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor)),
          ],
        ),
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  const _AppointmentCard({required this.appointment});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0), elevation: 2, shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showAppointmentDetailsDialog(context, appointment),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28, backgroundColor: kPrimaryColor.withOpacity(0.1),
                    child: Text(appointment.patientInitials, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kPrimaryColor)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(appointment.patientName, style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: kDarkTextColor)),
                        const SizedBox(height: 4),
                        Text("Age: ${appointment.patientAge}  •  Phone: ${appointment.patientPhone}", style: GoogleFonts.lato(fontSize: 13, color: kSubtleTextColor)),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              _buildDetailRow(icon: Icons.calendar_today, text: DateFormat('EEEE, MMMM d').format(appointment.appointmentDateTime)),
              const SizedBox(height: 8),
              _buildDetailRow(icon: Icons.access_time_filled, text: DateFormat.jm().format(appointment.appointmentDateTime)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(icon, color: kPrimaryColor, size: 20),
        const SizedBox(width: 12),
        Text(text, style: GoogleFonts.lato(fontSize: 15, fontWeight: FontWeight.w600)),
      ],
    );
  }

  void _showAppointmentDetailsDialog(BuildContext context, Appointment appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(appointment.patientName, style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: ListBody(
            children: <Widget>[
              _buildDialogRow(Icons.person_outline, "Patient ID: ${appointment.patientId}"),
              _buildDialogRow(Icons.cake_outlined, "Age: ${appointment.patientAge}"),
              _buildDialogRow(Icons.phone_outlined, "Phone: ${appointment.patientPhone}"),
              _buildDialogRow(Icons.location_city_outlined, "Location: ${appointment.patientCity}, ${appointment.patientState}"),
              _buildDialogRow(Icons.location_on_outlined, "Address: ${appointment.patientAddress}"),
              const Divider(height: 20),
              _buildDialogRow(Icons.check_circle_outline, "Status: ${appointment.status}"),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Close', style: TextStyle(color: kPrimaryColor, fontWeight: FontWeight.bold)),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: kSubtleTextColor, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: GoogleFonts.lato(fontSize: 15))),
        ],
      ),
    );
  }
}