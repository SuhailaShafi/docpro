import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart'; // for kDebugMode
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:docpro/services/auth_service.dart';

class ReceptionistAccessPage extends StatefulWidget {
  const ReceptionistAccessPage({super.key});

  @override
  State<ReceptionistAccessPage> createState() => _ReceptionistAccessPageState();
}

class _ReceptionistAccessPageState extends State<ReceptionistAccessPage> {
  bool _isLoadingPage = true;
  bool _isSearching = false;
  String? _pageError;
  List<dynamic> _linkedReceptionists = [];
  Map<String, dynamic>? _searchedReceptionist;
  String? _searchError;

  final TextEditingController _searchController = TextEditingController();
  final String _fetchLinkedUrl = "https://receptionist.askmydok.com/app_backend/get_linked_receptionists.php";
  final String _findUrl = "https://receptionist.askmydok.com/app_backend/find_receptionist.php";
  final String _manageUrl = "https://receptionist.askmydok.com/app_backend/manage_receptionist_access.php";

  @override
  void initState() {
    super.initState();
    _fetchLinkedData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int? get _doctorId {
    return AuthService.instance.currentUser?.id;
  }

  Future<void> _fetchLinkedData() async {
    if (_doctorId == null) {
      setState(() {
        _pageError = "You are not logged in.";
        _isLoadingPage = false;
      });
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(_fetchLinkedUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'doctor_id': _doctorId}),
      );
      if (!mounted) return;

      if (kDebugMode) {
        debugPrint("FETCH LINKED DATA RESPONSE: ${response.body}");
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        setState(() => _linkedReceptionists = data['linked']);
      } else {
        throw Exception(data['message'] ?? "Failed to load current access list.");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _pageError = e.toString().replaceFirst("Exception: ", ""));
      if (kDebugMode) {
        debugPrint("Fetch Linked Data Exception: $e");
      }
    } finally {
      if (mounted && _isLoadingPage) {
        setState(() => _isLoadingPage = false);
      }
    }
  }

  Future<void> _findReceptionist() async {
    FocusScope.of(context).unfocus();
    final idText = _searchController.text.trim();
    if (idText.isEmpty) return;

    setState(() {
      _isSearching = true;
      _searchedReceptionist = null;
      _searchError = null;
    });

    try {
      final response = await http.post(
        Uri.parse(_findUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'receptionist_id': idText}),
      );

      if (kDebugMode) {
        debugPrint('Server Response Status: ${response.statusCode}');
        debugPrint('Server Response Body: ${response.body}');
      }

      if (!mounted) return;
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        setState(() => _searchedReceptionist = data['data']);
      } else {
        throw Exception(data['message'] ?? "Search failed.");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _searchError = e.toString().replaceFirst("Exception: ", ""));
      if (kDebugMode) {
        debugPrint("Find Receptionist Exception: $e");
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _updateAccess(String action, int receptionistId) async {
    if (_doctorId == null) {
      _showSnackBar("Login session expired.", isError: true);
      return;
    }
    try {
      final response = await http.post(
        Uri.parse(_manageUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': action,
          'doctor_id': _doctorId,
          'receptionist_id': receptionistId,
        }),
      );
      if (!mounted) return;
      final data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        _showSnackBar(data['message'], isError: false);
        setState(() {
          _searchedReceptionist = null;
          _searchController.clear();
        });
        await _fetchLinkedData();
      } else {
        throw Exception(data['message'] ?? 'An unknown error occurred.');
      }
    } catch (e) {
      if (!mounted) return;
      _showSnackBar(e.toString().replaceFirst("Exception: ", ""), isError: true);
      if (kDebugMode) {
        debugPrint("Update Access Exception: $e");
      }
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.redAccent : Colors.green,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Receptionist Access',
            style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF022FA7),
        foregroundColor: Colors.white,
        elevation: 1,
      ),
      backgroundColor: Colors.grey[50],
      body: _isLoadingPage
          ? const Center(child: CircularProgressIndicator())
          : _pageError != null
          ? Center(
          child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Error: $_pageError',
                  style: const TextStyle(color: Colors.red))))
          : RefreshIndicator(
        onRefresh: _fetchLinkedData,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionHeader('Current Access'),
            _buildLinkedReceptionists(),
            const SizedBox(height: 32),
            _buildSectionHeader('Grant Access to New Receptionist'),
            _buildGrantAccessSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 12.0),
    child: Text(title,
        style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF022FA7))),
  );

  Widget _buildLinkedReceptionists() {
    if (_linkedReceptionists.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24.0),
        child: Center(
            child: Text('No receptionists currently have access.',
                style: TextStyle(color: Colors.grey))),
      );
    }
    return Column(
      children: _linkedReceptionists
          .map((r) => _buildReceptionistCard(r, isLinked: true))
          .toList(),
    );
  }

  Widget _buildGrantAccessSection() {
    return Column(
      children: [
        TextField(
          controller: _searchController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'Enter Receptionist ID',
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: const Icon(Icons.search),
              onPressed: _isSearching ? null : _findReceptionist,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_isSearching) const CircularProgressIndicator(),
        if (_searchError != null)
          Text(_searchError!, style: const TextStyle(color: Colors.red)),
        if (_searchedReceptionist != null)
          _buildReceptionistCard(_searchedReceptionist!, isLinked: false),
      ],
    );
  }

  Widget _buildReceptionistCard(Map<String, dynamic> receptionist,
      {required bool isLinked}) {
    final int id = receptionist['id'] ?? 0;
    if (id == 0) return const SizedBox.shrink();

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(
          isLinked
              ? Icons.person_pin_circle_rounded
              : Icons.person_add_alt_1_outlined,
          color: isLinked ? const Color(0xFF022FA7) : Colors.blueAccent,
          size: 40,
        ),
        title: Text(receptionist['full_name'] ?? 'No Name',
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(receptionist['email'] ?? 'No Email'),
        trailing: isLinked
            ? TextButton(
          onPressed: () => _updateAccess('revoke', id),
          child:
          const Text('Revoke', style: TextStyle(color: Colors.red)),
        )
            : ElevatedButton(
          onPressed: () => _updateAccess('grant', id),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
          ),
          child: const Text('Grant'),
        ),
      ),
    );
  }
}
