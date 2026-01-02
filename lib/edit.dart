// lib/edit_profile_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class EditProfilePage extends StatefulWidget {
  final int userId;
  const EditProfilePage({super.key, required this.userId});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  // --- STATE VARIABLES ---
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;
  static const Color primaryColor = Color(0xFF022FA7);

  // --- CONTROLLERS FOR ALL EDITABLE FIELDS ---
  final _fullNameController = TextEditingController();
  final _hospitalNameController = TextEditingController();
  final _experienceController = TextEditingController();
  final _feesController = TextEditingController();
  final _aboutController = TextEditingController();
  final _locationController = TextEditingController();
  final _achievementsController = TextEditingController();
  final _servicesInputController = TextEditingController();
  final _proceduresInputController = TextEditingController();
  final _specialtyInputController = TextEditingController();
  final _otherSpecializationInputController = TextEditingController();


  // --- STATE FOR DROPDOWNS AND CHIPS ---
  String? _selectedState, _selectedCity, _selectedSpecialty, _selectedDegree;
  List<String> _specializations = [];
  List<String> _services = [];
  List<String> _procedures = [];

  // --- DATA FOR DROPDOWNS ---
  Map<String, List<String>> _stateCityData = {};
  List<String> _cities = [];
  List<String> _specialtyList = [];
  List<String> _otherSpecializationOptions = [];
  final List<String> _medicalDegrees = ['MBBS', 'MD', 'MS', 'DM', 'MCh', 'DNB', 'BDS', 'MDS', 'BAMS', 'BHMS', 'BUMS'];

  // --- AVAILABILITY STATE ---
  Map<String, bool> _availableDays = {
    'Mon': false, 'Tue': false, 'Wed': false, 'Thu': false, 'Fri': false, 'Sat': false, 'Sun': false,
  };
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;


  @override
  void initState() {
    super.initState();
    _fetchAllData();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _hospitalNameController.dispose();
    _experienceController.dispose();
    _feesController.dispose();
    _aboutController.dispose();
    _locationController.dispose();
    _achievementsController.dispose();
    _servicesInputController.dispose();
    _proceduresInputController.dispose();
    _specialtyInputController.dispose();
    _otherSpecializationInputController.dispose();
    super.dispose();
  }

  // --- DATA HANDLING ---

  Future<void> _fetchAllData() async {
    setState(() => _isLoading = true);
    try {
      await Future.wait([
        _loadStateCityData(),
        _fetchSpecialties(),
        _fetchOtherSpecializations(),
      ]);
      if (mounted) {
        await _fetchAndPopulateProfile();
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceAll("Exception: ", ""));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchAndPopulateProfile() async {
    final response = await http.post(
      Uri.parse("https://receptionist.askmydok.com/app_backend/get_doctor_profile.php"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userId': widget.userId}),
    );

    if (response.statusCode != 200) throw Exception('Server responded with ${response.statusCode}');
    final decoded = jsonDecode(response.body);
    if (decoded['status'] != 'success') throw Exception(decoded['message']);

    if(mounted) _populateForm(decoded['data']);
  }

  void _populateForm(Map<String, dynamic> data) {
    _fullNameController.text = data['full_name'] ?? '';
    _experienceController.text = data['experience']?.toString() ?? '';
    _feesController.text = data['fees']?.toString() ?? '';
    _aboutController.text = data['about'] ?? '';
    _locationController.text = data['location'] ?? '';
    _achievementsController.text = data['achievements'] ?? '';
    _hospitalNameController.text = data['hospital_name'] ?? '';

    _selectedSpecialty = data['specialty'];
    if (_selectedSpecialty != null && !_specialtyList.contains(_selectedSpecialty)) {
      _specialtyInputController.text = _selectedSpecialty!;
      _selectedSpecialty = 'Other';
    }

    _selectedDegree = data['degree'];

    _selectedState = data['state'];
    if (_selectedState != null && _stateCityData.containsKey(_selectedState)) {
      _cities = _stateCityData[_selectedState]!;
      _selectedCity = data['city'];
    }

    _specializations = _jsonDecodeToList(data['specializations']);
    _services = _jsonDecodeToList(data['service']);
    _procedures = _jsonDecodeToList(data['procedure']);

    _populateAvailability(data['availability']);
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final availabilityData = {
        'days': _availableDays.entries.where((e) => e.value).map((e) => e.key).toList(),
        'startTime': _startTime?.format(context),
        'endTime': _endTime?.format(context)
      };

      final Map<String, dynamic> profileData = {
        'user_id': widget.userId,
        'full_name': _fullNameController.text,
        'specialty': _selectedSpecialty == 'Other' ? _specialtyInputController.text : _selectedSpecialty,
        'degree': _selectedDegree,
        'experience': _experienceController.text,
        'fees': _feesController.text,
        'about': _aboutController.text,
        'state': _selectedState,
        'city': _selectedCity,
        'location': _locationController.text,
        'specializations': jsonEncode(_specializations),
        'service': jsonEncode(_services),
        'procedure': jsonEncode(_procedures),
        'achievements': _achievementsController.text,
        'availability': jsonEncode(availabilityData),
      };

      final response = await http.post(
        Uri.parse("https://receptionist.askmydok.com/app_backend/update_doctor_profile.php"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(profileData),
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile Updated Successfully!"), backgroundColor: Colors.green));
          Navigator.of(context).pop(true);
        } else {
          throw Exception(responseData['message'] ?? "Unknown server error.");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}.");
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Update Failed: ${e.toString().replaceAll("Exception: ", "")}"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // --- UI & HELPER METHODS ---

  @override
  Widget build(BuildContext context) {
    final inputDecoration = InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12.0),
    );

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(title: const Text("Edit Profile"), elevation: 1),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Padding(padding: const EdgeInsets.all(16.0), child: Text("Error: $_error", style: const TextStyle(color: Colors.red))))
          : Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionCard(
              title: "Basic Information",
              children: [
                TextFormField(controller: _fullNameController, decoration: inputDecoration.copyWith(labelText: 'Full Name*'), validator: (v) => v!.isEmpty ? 'Name is required' : null),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: inputDecoration.copyWith(labelText: 'State*'), value: _selectedState,
                  items: _stateCityData.keys.map((state) => DropdownMenuItem(value: state, child: Text(state))).toList(),
                  onChanged: (value) => setState(() { _selectedState = value; _selectedCity = null; _cities = _stateCityData[value] ?? []; }),
                  validator: (v) => v == null ? 'State is required' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: inputDecoration.copyWith(labelText: 'City*'), value: _selectedCity,
                  items: _cities.map((city) => DropdownMenuItem(value: city, child: Text(city))).toList(),
                  onChanged: (value) => setState(() => _selectedCity = value),
                  validator: (v) => v == null ? 'City is required' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(controller: _locationController, decoration: inputDecoration.copyWith(labelText: 'Full Address / Clinic Location'), maxLines: 2),
              ],
            ),
            _buildSectionCard(
                title: "Professional Details",
                children: [
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: inputDecoration.copyWith(labelText: 'Primary Specialty*'),
                    value: _selectedSpecialty,
                    items: [
                      ..._specialtyList,
                      'Other'
                    ].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                    onChanged: (value) => setState(() => _selectedSpecialty = value),
                    validator: (v) => v == null ? 'Specialty is required' : null,
                  ),
                  if (_selectedSpecialty == 'Other')
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: TextFormField(
                        controller: _specialtyInputController,
                        decoration: inputDecoration.copyWith(labelText: 'Specify Primary Specialty*'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Please specify your specialty';
                          }
                          return null;
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: inputDecoration.copyWith(labelText: 'Primary Degree*'), value: _selectedDegree,
                    items: _medicalDegrees.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                    onChanged: (value) => setState(() => _selectedDegree = value),
                    validator: (v) => v == null ? 'Degree is required' : null,
                  ),
                  const SizedBox(height: 16),
                  // --- MODIFIED: Added an onTap event to show a message ---
                  TextFormField(
                    controller: _hospitalNameController,
                    readOnly: true,
                    onTap: () {
                      // Show a snackbar message when the field is tapped
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Hospital name is locked and cannot be changed."),
                          backgroundColor: Colors.blueGrey,
                        ),
                      );
                    },
                    decoration: inputDecoration.copyWith(
                      labelText: 'Hospital (Locked)',
                      filled: true,
                      fillColor: Colors.grey[200], // Visual cue for locked state
                      suffixIcon: const Icon(Icons.lock, size: 18),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(controller: _experienceController, decoration: inputDecoration.copyWith(labelText: 'Years of Experience*'), keyboardType: TextInputType.number, validator: (v) => v!.trim().isEmpty ? 'Experience is required' : null),
                  const SizedBox(height: 16),
                  TextFormField(controller: _feesController, decoration: inputDecoration.copyWith(labelText: 'Consultation Fees (INR)'), keyboardType: TextInputType.number),
                  const SizedBox(height: 16),
                  TextFormField(controller: _aboutController, decoration: inputDecoration.copyWith(labelText: 'About You'), maxLines: 3),
                ]
            ),
            _buildSectionCard(
                title: "Other Profile Details",
                children: [
                  _buildMultiSelectChipSection(
                    title: "Other Specializations",
                    chips: _specializations,
                    onAdd: _showMultiSelectSpecializationDialog,
                    controller: _otherSpecializationInputController,
                    inputDecoration: inputDecoration,
                  ),
                  _buildChipInputSection(title: "Services Offered", chips: _services, inputDecoration: inputDecoration, controller: _servicesInputController),
                  _buildChipInputSection(title: "Procedures Performed", chips: _procedures, inputDecoration: inputDecoration, controller: _proceduresInputController),
                  const SizedBox(height: 16),
                  TextFormField(controller: _achievementsController, decoration: inputDecoration.copyWith(labelText: 'Achievements & Awards'), maxLines: 3),
                ]
            ),
            _buildSectionCard(
              title: "Weekly Availability",
              children: [
                Wrap(
                  spacing: 8.0, runSpacing: 4.0,
                  children: _availableDays.keys.map((day) => FilterChip(
                    label: Text(day, style: const TextStyle(fontSize: 12)),
                    selected: _availableDays[day]!,
                    onSelected: (bool selected) => setState(() => _availableDays[day] = selected),
                    selectedColor: primaryColor.withOpacity(0.2),
                    visualDensity: VisualDensity.compact,
                  )).toList(),
                ),
                const Divider(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.access_time),
                      onPressed: () async {
                        final time = await showTimePicker(context: context, initialTime: _startTime ?? TimeOfDay.now());
                        if (time != null) setState(() => _startTime = time);
                      },
                      label: Text(_startTime != null ? 'From: ${_startTime!.format(context)}' : 'Start Time'),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.access_time_filled),
                      onPressed: () async {
                        final time = await showTimePicker(context: context, initialTime: _endTime ?? TimeOfDay.now());
                        if (time != null) setState(() => _endTime = time);
                      },
                      label: Text(_endTime != null ? 'To: ${_endTime!.format(context)}' : 'End Time'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton.icon(
          icon: _isSaving ? const SizedBox.shrink() : const Icon(Icons.save_alt_outlined),
          onPressed: _isSaving ? null : _updateProfile,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          label: _isSaving ? const CircularProgressIndicator(color: Colors.white) : const Text("Save Changes", style: TextStyle(fontSize: 18)),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor)),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildMultiSelectChipSection({
    required String title,
    required List<String> chips,
    required VoidCallback onAdd,
    TextEditingController? controller,
    InputDecoration? inputDecoration,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (chips.isEmpty)
            const Padding(
              padding: EdgeInsets.only(bottom: 8.0),
              child: Text("None selected.", style: TextStyle(color: Colors.grey)),
            )
          else
            Wrap(
                spacing: 6.0, runSpacing: 0.0,
                children: chips.map((chip) => Chip(
                  label: Text(chip),
                  onDeleted: () => setState(() => chips.remove(chip)),
                  deleteIconColor: Colors.red.shade700,
                )).toList()
            ),
          const SizedBox(height: 8),
          Center(
            child: OutlinedButton.icon(
                icon: const Icon(Icons.add_circle_outline),
                label: const Text("Select From List"),
                onPressed: onAdd
            ),
          ),
          if (controller != null && inputDecoration != null) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Divider(),
            ),
            TextFormField(
              controller: controller,
              decoration: inputDecoration.copyWith(
                labelText: 'Or add custom entry',
                hintText: 'Type here and press Enter',
              ),
              onFieldSubmitted: (value) {
                if (value.trim().isNotEmpty && !chips.contains(value.trim())) {
                  setState(() {
                    chips.add(value.trim());
                    controller.clear();
                  });
                }
              },
            ),
          ]
        ]),
      ),
      const SizedBox(height: 16),
    ]);
  }


  Widget _buildChipInputSection({required String title, required List<String> chips, required InputDecoration inputDecoration, TextEditingController? controller}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chips.isEmpty) const Text("None specified.", style: TextStyle(color: Colors.grey))
            else Wrap(
              spacing: 6.0, runSpacing: 0.0,
              children: chips.map((chip) => Chip(
                label: Text(chip),
                onDeleted: () => setState(() => chips.remove(chip)),
                deleteIconColor: Colors.red.shade700,
              )).toList(),
            ),
            if (controller != null) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: controller,
                decoration: inputDecoration.copyWith(labelText: 'Type and press Enter to add'),
                onFieldSubmitted: (value) {
                  if (value.trim().isNotEmpty && !chips.contains(value.trim())) {
                    setState(() { chips.add(value.trim()); controller.clear(); });
                  }
                },
              ),
            ]
          ],
        ),
      ),
      const SizedBox(height: 16),
    ]);
  }

  // --- DATA PARSING AND LOADING HELPERS ---

  List<String> _jsonDecodeToList(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) return [];
    try {
      return List<String>.from(jsonDecode(jsonString));
    } catch (e) {
      return [];
    }
  }

  void _populateAvailability(String? jsonString) {
    if (jsonString == null || jsonString.isEmpty) return;
    try {
      final data = jsonDecode(jsonString);
      final days = List<String>.from(data['days'] ?? []);
      Map<String, bool> newAvailableDays = Map.from(_availableDays).map((key, value) => MapEntry(key, false));
      for (var day in days) {
        if (newAvailableDays.containsKey(day)) newAvailableDays[day] = true;
      }
      _availableDays = newAvailableDays;
      _startTime = _parseTimeOfDay(data['startTime']);
      _endTime = _parseTimeOfDay(data['endTime']);
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Could not parse availability: $e");
      }
    }
  }  // ✅ properly closed here


  TimeOfDay? _parseTimeOfDay(String? timeString) {
    if (timeString == null || !timeString.contains(':')) return null;
    try {
      final parts = timeString.split(RegExp(r'[:\s]'));
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);
      if (parts.length > 2 && (parts[2].toLowerCase().contains('pm')) && hour != 12) hour += 12;
      if (parts.length > 2 && (parts[2].toLowerCase().contains('am')) && hour == 12) hour = 0;
      return TimeOfDay(hour: hour, minute: minute);
    } catch(e) {
      return null;
    }
  }

  Future<void> _loadStateCityData() async {
    final jsonStr = await rootBundle.loadString('assets/state_cities.json');
    final data = json.decode(jsonStr) as Map<String, dynamic>;
    _stateCityData = data.map((key, value) => MapEntry(key, List<String>.from(value)..sort()));
  }

  Future<void> _fetchSpecialties() async {
    final response = await http.get(Uri.parse('https://receptionist.askmydok.com/app_backend/get_specialties.php'));
    if (response.statusCode == 200) {
      _specialtyList = List<String>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load specialties');
    }
  }

  Future<void> _fetchOtherSpecializations() async {
    final response = await http.get(Uri.parse('https://receptionist.askmydok.com/app_backend/get_other_specialization.php'));
    if (response.statusCode == 200) {
      _otherSpecializationOptions = List<String>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load other specializations');
    }
  }

  Future<void> _showMultiSelectSpecializationDialog() async {
    final List<String>? result = await showDialog<List<String>>(
      context: context,
      builder: (BuildContext context) {
        final TextEditingController searchController = TextEditingController();
        final List<String> tempSelected = List.from(_specializations);
        List<String> filteredOptions = List.from(_otherSpecializationOptions);

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            void filterSearchResults(String query) {
              if (query.isNotEmpty) {
                filteredOptions = _otherSpecializationOptions
                    .where((item) => item.toLowerCase().contains(query.toLowerCase()))
                    .toList();
              } else {
                filteredOptions = List.from(_otherSpecializationOptions);
              }
              setStateDialog(() {});
            }

            return AlertDialog(
              title: const Text('Select Specializations'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: searchController,
                      onChanged: filterSearchResults,
                      decoration: const InputDecoration(labelText: 'Search', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: filteredOptions.length,
                        itemBuilder: (BuildContext context, int index) {
                          final option = filteredOptions[index];
                          return CheckboxListTile(
                            title: Text(option),
                            value: tempSelected.contains(option),
                            onChanged: (bool? value) {
                              setStateDialog(() {
                                if (value == true) {
                                  if (!tempSelected.contains(option)) tempSelected.add(option);
                                } else {
                                  tempSelected.remove(option);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(context).pop()),
                ElevatedButton(child: const Text('Done'), onPressed: () => Navigator.of(context).pop(tempSelected)),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() => _specializations = result);
    }
  }
}