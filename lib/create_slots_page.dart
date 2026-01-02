import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:docpro/services/auth_service.dart';
import 'package:docpro/renew_subscription_page.dart';

// --- Data model for an availability block ---
class AvailabilitySlot {
  final int id;
  final String startDate;
  final String endDate;
  final String startTime;
  final String endTime;
  final int slotDuration;
  final int patientsPerSlot;

  AvailabilitySlot({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.startTime,
    required this.endTime,
    required this.slotDuration,
    required this.patientsPerSlot,
  });

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) {
    return AvailabilitySlot(
      // The keys here (e.g., 'start_date') should match what the *get_availability.php*
      // script and the *set_availability.php* script return in their 'data' array.
      // Your PHP uses snake_case in the database response, so these are correct.
      id: json['id'],
      startDate: json['start_date'],
      endDate: json['end_date'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      slotDuration: json['slot_duration_minutes'],
      patientsPerSlot: json['patients_per_slot'],
    );
  }
}

// --- UI Constants ---
const kPrimaryColor = Color(0xFF0033A0);
const kTextColor = Color(0xFF003366);
const kCardColor = Colors.white;
const kBackgroundColor = Color(0xFFF4F7FF);
const kDefaultPadding = 16.0;

class SetAvailabilityPage extends StatefulWidget {
  const SetAvailabilityPage({Key? key}) : super(key: key);
  @override
  State<SetAvailabilityPage> createState() => _SetAvailabilityPageState();
}

class _SetAvailabilityPageState extends State<SetAvailabilityPage> {
  // --- Form State ---
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  final TextEditingController _slotDurationController =
  TextEditingController(text: '15');
  final TextEditingController _patientsPerSlotController =
  TextEditingController(text: '1');
  // --- Display State ---
  bool _isLoadingSlots = true;
  List<AvailabilitySlot> _existingSlots = [];
  String? _fetchError;
  // --- Status Check State ---
  bool _isCheckingStatus = true;
  bool _isVerified = false;
  bool _isSubscriptionActive = false;
  String _statusMessage = '';
  String? _statusCheckError;

  @override
  void initState() {
    super.initState();
    _checkDoctorStatus();
  }

  @override
  void dispose() {
    _patientsPerSlotController.dispose();
    _slotDurationController.dispose();
    super.dispose();
  }

  Future<void> _checkDoctorStatus() async {
    if (!mounted) return;
    setState(() {
      _isCheckingStatus = true;
      _statusCheckError = null;
    });
    try {
      final user = AuthService.instance.currentUser;
      if (user == null) throw Exception("You are not logged in.");
      final url = Uri.parse(
          'https://receptionist.askmydok.com/app_backend/check_doctor_status.php');
      final response = await http.post(url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'userId': user.id}));
      if (!mounted) return;
      final decoded = jsonDecode(response.body);
      if (decoded['status'] == 'success') {
        setState(() {
          _isVerified = decoded['isVerified'];
          _isSubscriptionActive = decoded['isSubscriptionActive'];
          _statusMessage = decoded['message'];
        });
        if (_isVerified && _isSubscriptionActive) {
          _fetchAvailability();
        }
      } else {
        throw Exception(decoded['message'] ?? 'Failed to check profile status.');
      }
    } catch (e) {
      if (mounted) {
        setState(
                () => _statusCheckError = e.toString().replaceFirst("Exception: ", ""));
      }
    } finally {
      if (mounted) setState(() => _isCheckingStatus = false);
    }
  }

  Future<void> _generateSlots() async {
    // Show a loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => const Dialog(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Text("Generating slots..."),
            ],
          ),
        ),
      ),
    );

    try {
      final user = AuthService.instance.currentUser;
      if (user == null) {
        throw Exception("Authentication error. Please log in again.");
      }

      // --- Input Validation ---
      if (_endDate.isBefore(_startDate)) {
        throw Exception("End date cannot be before the start date.");
      }
      final now = DateTime.now();
      final startDateTime = DateTime(now.year, now.month, now.day, _startTime.hour, _startTime.minute);
      final endDateTime = DateTime(now.year, now.month, now.day, _endTime.hour, _endTime.minute);
      if (endDateTime.isBefore(startDateTime)) {
        throw Exception("End time cannot be before the start time.");
      }

      // --- FIX 1: Corrected the URL to match your PHP file name ---
      final url = Uri.parse('https://receptionist.askmydok.com/app_backend/set_availability.php');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        // --- FIX 2: Changed all keys to camelCase to match the PHP script ---
        body: jsonEncode({
          'doctorId': user.id,
          'startDate': DateFormat('yyyy-MM-dd').format(_startDate),
          'endDate': DateFormat('yyyy-MM-dd').format(_endDate),
          'startTime': '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}:00',
          'endTime': '${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}:00',
          'slotDuration': int.tryParse(_slotDurationController.text) ?? 15,
          'patientsPerSlot': int.tryParse(_patientsPerSlotController.text) ?? 1,
        }),
      );

      // Close the loading dialog
      if (mounted) Navigator.of(context).pop();

      final responseBody = jsonDecode(response.body);

      // Status code 201 means "Created" which is what the PHP script sends
      if (response.statusCode == 201 && responseBody['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Availability block created successfully!'),
              backgroundColor: Colors.green,
            ),
          );

          // --- FIX 3: Use the updated list returned from the PHP script directly ---
          // This is more efficient than calling _fetchAvailability() again.
          final List<dynamic> data = responseBody['data'];
          setState(() {
            _existingSlots = data.map((json) => AvailabilitySlot.fromJson(json)).toList();
          });
        }
      } else {
        // Use the error message from the server
        throw Exception(responseBody['message'] ?? 'An unknown error occurred.');
      }
    } catch (e) {
      // Ensure loading dialog is closed on error
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString().replaceFirst("Exception: ", "")}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }


  Future<void> _fetchAvailability() async {
    setState(() {
      _isLoadingSlots = true;
      _fetchError = null;
    });
    try {
      final user = AuthService.instance.currentUser;
      if (user == null) throw Exception("You are not logged in.");
      final url = Uri.parse(
          'https://receptionist.askmydok.com/app_backend/get_availability.php');
      final response = await http.post(url,
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode({'doctorId': user.id}));
      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        if (responseBody['success'] == true) {
          final List<dynamic> data = responseBody['data'];
          if (mounted) {
            setState(() => _existingSlots =
                data.map((json) => AvailabilitySlot.fromJson(json)).toList());
          }
        } else {
          throw Exception(responseBody['message']);
        }
      } else {
        throw Exception('Failed to load availability from server.');
      }
    } catch (e) {
      if (mounted) setState(() => _fetchError = e.toString());
    } finally {
      if (mounted) setState(() => _isLoadingSlots = false);
    }
  }

  Future<void> _showConfirmationDialog() async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Availability'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Text('Please review the details below before generating the slots.'),
                const SizedBox(height: 16),
                Text('Date Range: ${_formatDate(_startDate)} to ${_formatDate(_endDate)}'),
                Text('Time: ${_formatTime(_startTime)} to ${_formatTime(_endTime)}'),
                Text('Slot Duration: ${_slotDurationController.text} minutes'),
                Text('Patients per Slot: ${_patientsPerSlotController.text}'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor),
              child: const Text('Confirm & Generate', style: TextStyle(color: Colors.white)),
              onPressed: () {
                Navigator.of(context).pop();
                _generateSlots();
              },
            ),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) => DateFormat('EEE, MMM d, yyyy').format(date);
  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    return DateFormat.jm()
        .format(DateTime(now.year, now.month, now.day, time.hour, time.minute));
  }

  String _formatTimeString(String timeStr) {
    try {
      final time = TimeOfDay(
          hour: int.parse(timeStr.substring(0, 2)),
          minute: int.parse(timeStr.substring(3, 5)));
      return _formatTime(time);
    } catch (e) {
      return timeStr;
    }
  }

  Future<void> _selectDate(BuildContext context, {required bool isStartDate}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate;
          }
        } else {
          _endDate = picked;
          if (_startDate.isAfter(_endDate)) {
            _startDate = _endDate;
          }
        }
      });
    }
  }

  Future<void> _selectTime(BuildContext context, {required bool isStartTime}) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? _startTime : _endTime,
    );
    if (picked != null && mounted) {
      setState(() {
        if (isStartTime) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text('Manage Schedule',
            style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
      ),
      body: _buildBodyContent(),
    );
  }

  Widget _buildBodyContent() {
    if (_isCheckingStatus) {
      return const Center(
          child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text("Checking your account status...")
              ]));
    }
    if (_statusCheckError != null) {
      return Center(
          child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text("Error: $_statusCheckError",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 16))));
    }
    if (_isVerified && _isSubscriptionActive) {
      return _buildAvailabilityForm();
    } else {
      return _buildStatusMessageWidget();
    }
  }

  Widget _buildStatusMessageWidget() {
    final bool isExpired = _isVerified && !_isSubscriptionActive;
    final icon = isExpired
        ? Icons.credit_card_off_rounded
        : Icons.hourglass_empty_rounded;
    final title = isExpired ? 'Subscription Expired' : 'Profile Not Verified';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(kDefaultPadding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(title,
                style: GoogleFonts.lato(
                    fontSize: 22, fontWeight: FontWeight.bold, color: kTextColor),
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(_statusMessage,
                style: GoogleFonts.lato(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center),
            const SizedBox(height: 32),
            if (isExpired)
              ElevatedButton.icon(
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('Renew Subscription'),
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const RenewSubscriptionPage()),
                  );
                  if (result == true && mounted) {
                    _checkDoctorStatus();
                  }
                },
                style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: kPrimaryColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))),
              )
            else
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Status'),
                onPressed: _checkDoctorStatus,
                style: ElevatedButton.styleFrom(
                    foregroundColor: kPrimaryColor,
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: kPrimaryColor))),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvailabilityForm() {
    return RefreshIndicator(
      onRefresh: _fetchAvailability,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCard(child: InkWell(onTap: () => _selectDate(context, isStartDate: true), child: Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Row(children: [const Icon(Icons.calendar_today_rounded, color: kPrimaryColor, size: 28), const SizedBox(width: kDefaultPadding), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('START DATE', style: GoogleFonts.lato(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.bold)), Text(_formatDate(_startDate), style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w600, color: kTextColor)),]), const Spacer(), Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[400]),])))),
            const SizedBox(height: kDefaultPadding),
            _buildCard(child: InkWell(onTap: () => _selectDate(context, isStartDate: false), child: Padding(padding: const EdgeInsets.symmetric(vertical: 8.0), child: Row(children: [const Icon(Icons.event_note_rounded, color: kPrimaryColor, size: 28), const SizedBox(width: kDefaultPadding), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('END DATE', style: GoogleFonts.lato(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.bold)), Text(_formatDate(_endDate), style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w600, color: kTextColor)),]), const Spacer(), Icon(Icons.arrow_forward_ios_rounded, color: Colors.grey[400]),])))),
            const SizedBox(height: kDefaultPadding),
            _buildCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('OPERATING HOURS', style: GoogleFonts.lato(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.bold)), const SizedBox(height: 10), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Expanded(child: _buildTimePickerField(context, time: _startTime, onTap: () => _selectTime(context, isStartTime: true), label: 'Start Time')), const SizedBox(width: kDefaultPadding / 2), const Icon(Icons.arrow_forward_rounded, color: kPrimaryColor, size: 28), const SizedBox(width: kDefaultPadding / 2), Expanded(child: _buildTimePickerField(context, time: _endTime, onTap: () => _selectTime(context, isStartTime: false), label: 'End Time')),]),])),
            const SizedBox(height: kDefaultPadding),
            _buildCard(child: Row(children: [const Icon(Icons.hourglass_empty_rounded, color: kPrimaryColor, size: 28), const SizedBox(width: kDefaultPadding), Text('SLOT DURATION', style: GoogleFonts.lato(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.bold)), const Spacer(), SizedBox(width: 100, child: TextField(controller: _slotDurationController, keyboardType: TextInputType.number, textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w600, color: kTextColor), decoration: InputDecoration(isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kPrimaryColor, width: 2)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)), suffixText: 'min', suffixStyle: GoogleFonts.lato(color: Colors.grey[600])),)),])),
            const SizedBox(height: kDefaultPadding),
            _buildCard(child: Row(children: [const Icon(Icons.people_alt_rounded, color: kPrimaryColor, size: 28), const SizedBox(width: kDefaultPadding), Text('PATIENTS PER SLOT', style: GoogleFonts.lato(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.bold)), const Spacer(), SizedBox(width: 70, child: TextField(controller: _patientsPerSlotController, keyboardType: TextInputType.number, textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w600, color: kTextColor), decoration: InputDecoration(isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kPrimaryColor, width: 2)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300))),)),])),
            const SizedBox(height: kDefaultPadding * 2),
            SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _showConfirmationDialog, icon: const Icon(Icons.add_circle_outline_rounded, size: 28), label: Text('Generate Slots', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: kPrimaryColor, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 5, shadowColor: kPrimaryColor.withOpacity(0.4)),)),
            const SizedBox(height: kDefaultPadding * 2),
            const Divider(thickness: 1.5),
            const SizedBox(height: kDefaultPadding),
            Text('Your Availability Blocks', style: GoogleFonts.lato(fontSize: 20, fontWeight: FontWeight.bold, color: kTextColor)),
            const SizedBox(height: kDefaultPadding),
            _buildExistingSlotsList(),
          ],
        ),
      ),
    );
  }

  Widget _buildExistingSlotsList() {
    if (_isLoadingSlots) return const Center(child: CircularProgressIndicator());
    if (_fetchError != null)
      return Center(
          child: Text('Error: $_fetchError',
              style: const TextStyle(color: Colors.red)));
    if (_existingSlots.isEmpty) {
      return Center(
          child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text('No slots have been generated yet.',
                  textAlign: TextAlign.center,
                  style:
                  GoogleFonts.lato(fontSize: 16, color: Colors.grey[600]))));
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _existingSlots.length,
      itemBuilder: (context, index) {
        final slot = _existingSlots[index];
        return Card(
          margin: const EdgeInsets.only(bottom: kDefaultPadding / 2),
          elevation: 2,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading:
            const Icon(Icons.calendar_month_rounded, color: kPrimaryColor),
            title: Text(
                '${_formatDateString(slot.startDate)} to ${_formatDateString(slot.endDate)}',
                style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
            subtitle: Text(
                '${_formatTimeString(slot.startTime)} - ${_formatTimeString(slot.endTime)} (${slot.slotDuration} min slots, ${slot.patientsPerSlot} patient/slot)',
                style: GoogleFonts.lato()),
          ),
        );
      },
    );
  }

  String _formatDateString(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return _formatDate(date);
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildCard({required Widget child}) {
    return Container(
        padding: const EdgeInsets.all(kDefaultPadding),
        decoration: BoxDecoration(
            color: kCardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4))
            ]),
        child: child);
  }

  Widget _buildTimePickerField(BuildContext context,
      {required TimeOfDay time,
        required VoidCallback onTap,
        required String label}) {
    return InkWell(
        onTap: onTap,
        child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            decoration: BoxDecoration(
                color: kBackgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300)),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(label,
                      style: GoogleFonts.lato(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(_formatTime(time),
                      style: GoogleFonts.lato(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: kTextColor),
                      textAlign: TextAlign.center)
                ])));
  }
}