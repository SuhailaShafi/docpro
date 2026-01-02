import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'package:intl_phone_number_input/intl_phone_number_input.dart';

import 'dart:io';
import 'dart:convert';
import 'dart:math';

import 'package:docpro/payment_page.dart';


// --- Custom TextInputFormatter for Date of Birth (UNCHANGED) ---
class DateTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    String newTextString = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < newTextString.length; i++) {
      buffer.write(newTextString[i]);
      if ((i == 3 || i == 5) && i != newTextString.length - 1) {
        buffer.write('-');
      }
    }
    final formattedText = buffer.toString();
    return newValue.copyWith(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }
}

// --- DATA MODELS (UNCHANGED) ---
class EducationEntry {
  final String degree;
  final String college;
  final String year;

  EducationEntry({required this.degree, required this.college, required this.year});

  Map<String, dynamic> toJson() => {'degree': degree, 'college': college, 'year': year};
}

class RegistrationEntry {
  final String council;
  final String number;
  final String year;

  RegistrationEntry({required this.council, required this.number, required this.year});

  Map<String, dynamic> toJson() => {'council': council, 'number': number, 'year': year};
}


// --- MAIN WIDGET ---
class CreateDoctorProfilePage extends StatefulWidget {
  final int userId;
  const CreateDoctorProfilePage({super.key, required this.userId});

  @override
  State<CreateDoctorProfilePage> createState() => _CreateDoctorProfilePageState();
}

class _CreateDoctorProfilePageState extends State<CreateDoctorProfilePage> {
  // --- KEYS AND CONTROLLERS ---
  final _formKey = GlobalKey<FormState>();
  final PageController _pageController = PageController();
  final _fullNameController = TextEditingController();
  final _dobController = TextEditingController();
  final _hospitalNameController = TextEditingController();
  final _experienceController = TextEditingController();
  final _feesController = TextEditingController();
  final _aboutController = TextEditingController();
  final _locationController = TextEditingController();
  final _phoneController = TextEditingController();
  final _achievementsController = TextEditingController();
  final _servicesInputController = TextEditingController();
  final _proceduresInputController = TextEditingController();
  final _otherDegreeController = TextEditingController();
  final _specialtyDisplayController = TextEditingController();
  // --- MODIFIED: Added a controller for the custom specialization input ---
  final _otherSpecializationInputController = TextEditingController();


  // --- STATE VARIABLES (UNCHANGED) ---
  int _currentPage = 0;
  static const Color primaryColor = Color(0xFF022FA7);

  List<EducationEntry> _educationEntries = [];
  List<RegistrationEntry> _registrationEntries = [];
  List<String> _specializations = [];
  List<String> _services = [];
  List<String> _procedures = [];

  Map<String, bool> _availableDays = {
    'Mon': false, 'Tue': false, 'Wed': false, 'Thu': false, 'Fri': false, 'Sat': false, 'Sun': false,
  };
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  PhoneNumber _phoneNumber = PhoneNumber(isoCode: 'IN');
  String _fullPhoneNumber = '';
  String _cleanPhoneNumber = '';

  String? _selectedState, _selectedCity, _selectedDegree, _selectedSpecialty, _selectedHospital;
  Map<String, List<String>> _stateCityData = {};
  List<String> _cities = [];

  List<String> _hospitalList = [];
  bool _isLoadingHospitals = true;
  String? _hospitalApiError;
  List<String> _specialtyList = [];
  bool _isLoadingSpecialties = true;
  String? _specialtyApiError;
  List<String> _otherSpecializationOptions = [];
  bool _isLoadingOtherSpecializations = true;
  String? _otherSpecializationsApiError;


  bool _showOtherHospitalField = false;
  bool _showOtherDegreeField = false;

  final List<String> _medicalDegrees = ['MBBS', 'MD', 'MS', 'DM', 'MCh', 'DNB', 'BDS', 'MDS', 'BAMS', 'BHMS', 'BUMS'];
  File? _profileImageFile;
  List<File> _documentFiles = [];


  @override
  void initState() {
    super.initState();
    _loadStateCityData();
    _fetchHospitals();
    _fetchSpecialties();
    _fetchOtherSpecializations();
    _phoneController.addListener(_limitPhoneNumberLength);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fullNameController.dispose();
    _dobController.dispose();
    _hospitalNameController.dispose();
    _experienceController.dispose();
    _feesController.dispose();
    _aboutController.dispose();
    _locationController.dispose();
    _phoneController.removeListener(_limitPhoneNumberLength);
    _phoneController.dispose();
    _achievementsController.dispose();
    _servicesInputController.dispose();
    _proceduresInputController.dispose();
    _otherDegreeController.dispose();
    _specialtyDisplayController.dispose();
    // --- MODIFIED: Dispose the new controller ---
    _otherSpecializationInputController.dispose();
    super.dispose();
  }

  // --- PHONE NUMBER LIMITER (UNCHANGED) ---
  void _limitPhoneNumberLength() {
    String text = _phoneController.text;
    String digitsOnly = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length > 10) {
      digitsOnly = digitsOnly.substring(0, 10);
    }
    if (_phoneController.text != digitsOnly) {
      _phoneController.value = _phoneController.value.copyWith(
        text: digitsOnly,
        selection: TextSelection.collapsed(offset: digitsOnly.length),
      );
    }
  }

  // --- DATA FETCHING METHODS (UNCHANGED) ---
  Future<void> _loadStateCityData() {
    return rootBundle.loadString('assets/state_cities.json').then((jsonStr) {
      if (!mounted) return;
      final data = json.decode(jsonStr) as Map<String, dynamic>;
      setState(() {
        _stateCityData = data.map((key, value) {
          final cities = List<String>.from(value)..sort();
          return MapEntry(key, cities);
        });
      });
    }).catchError((e) {
      if (kDebugMode) {
        debugPrint("Error loading state_cities.json: $e");
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Could not load location data."),
            backgroundColor: Colors.red));
      }
    });
  }

  Future<void> _fetchSpecialties() async {
    const String apiUrl = 'https://receptionist.askmydok.com/app_backend/get_specialties.php';
    setState(() { _isLoadingSpecialties = true; _specialtyApiError = null; });
    try {
      final response = await http.get(Uri.parse(apiUrl)).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (!mounted) return;
        setState(() {
          _specialtyList = data.map((item) => item.toString()).toList();
          _isLoadingSpecialties = false;
        });
      } else {
        throw Exception('Failed to load specialties. Status: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _specialtyApiError = e.toString();
        _isLoadingSpecialties = false;
      });
    }
  }

  Future<void> _fetchOtherSpecializations() async {
    const String apiUrl = 'https://receptionist.askmydok.com/app_backend/get_other_specializations.php';
    setState(() { _isLoadingOtherSpecializations = true; _otherSpecializationsApiError = null; });
    try {
      final response = await http.get(Uri.parse(apiUrl)).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (!mounted) return;
        setState(() {
          _otherSpecializationOptions = data.map((item) => item.toString()).toList();
          _isLoadingOtherSpecializations = false;
        });
      } else {
        throw Exception('Failed to load other specializations. Status: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _otherSpecializationsApiError = e.toString();
        _isLoadingOtherSpecializations = false;
      });
    }
  }

  Future<void> _fetchHospitals() async {
    const String apiUrl = 'https://receptionist.askmydok.com/app_backend/get_hospitals.php';
    setState(() { _isLoadingHospitals = true; _hospitalApiError = null; });
    try {
      final response = await http.get(Uri.parse(apiUrl)).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (!mounted) return;
        setState(() {
          _hospitalList = data.map((item) => item.toString()).toList();
          _isLoadingHospitals = false;
        });
      } else {
        throw Exception('Failed to load hospitals. Status: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hospitalApiError = e.toString();
        _isLoadingHospitals = false;
      });
    }
  }

  // --- FILE PICKING METHODS (UNCHANGED) ---
  Future<void> _pickProfileImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (pickedFile != null) {
      setState(() => _profileImageFile = File(pickedFile.path));
    }
  }

  Future<void> _pickDocuments() async {
    final result = await FilePicker.platform.pickFiles(
        allowMultiple: true, type: FileType.custom, allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png']);
    if (result != null) {
      setState(() => _documentFiles.addAll(result.paths.where((path) => path != null).map((path) => File(path!))));
    }
  }

  // --- NAVIGATION AND SUBMISSION (UNCHANGED) ---
  void _nextPage() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      if (_currentPage == 2) {
        if (_educationEntries.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Please add at least one education entry.'),
            backgroundColor: Colors.red,
          ));
          return;
        }
        if (_registrationEntries.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Please add at least one registration entry.'),
            backgroundColor: Colors.red,
          ));
          return;
        }
      }

      if (_currentPage == 3 && _profileImageFile == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Please upload a profile picture to continue.'),
            backgroundColor: Colors.red));
        return;
      }
      if (_currentPage == 3 && _documentFiles.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Please upload at least one verification document.'),
            backgroundColor: Colors.red));
        return;
      }
      if (_currentPage < 3) {
        _pageController.animateToPage(_currentPage + 1, duration: const Duration(milliseconds: 400), curve: Curves.easeIn);
      } else {
        _proceedToPayment();
      }
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.animateToPage(_currentPage - 1, duration: const Duration(milliseconds: 400), curve: Curves.easeIn);
    }
  }

  void _proceedToPayment() {
    if (!_formKey.currentState!.validate()) return;

    final String finalHospitalName = _selectedHospital == 'Other' ? _hospitalNameController.text : _selectedHospital ?? '';
    final String finalDegree = _selectedDegree == 'Other' ? _otherDegreeController.text : _selectedDegree ?? '';

    final availabilityData = {
      'days': _availableDays.entries.where((e) => e.value).map((e) => e.key).toList(),
      'startTime': _startTime?.format(context),
      'endTime': _endTime?.format(context),
    };

    final Map<String, dynamic> profileData = {
      'user_id': widget.userId.toString(),
      'full_name': _fullNameController.text,
      'dob': _dobController.text,
      'phone_number': _fullPhoneNumber,
      'state': _selectedState ?? '',
      'city': _selectedCity ?? '',
      'location': _locationController.text,
      'specialty': _selectedSpecialty ?? '',
      'degree': finalDegree,
      'hospital_name': finalHospitalName,
      'experience': _experienceController.text,
      'fees': _feesController.text,
      'about': _aboutController.text,
      'profile_image_file': _profileImageFile,
      'document_files': _documentFiles,
      'education': jsonEncode(_educationEntries.map((e) => e.toJson()).toList()),
      'specializations': jsonEncode(_specializations),
      'achievements': _achievementsController.text,
      'service': jsonEncode(_services),
      'procedure': jsonEncode(_procedures),
      'registration': jsonEncode(_registrationEntries.map((e) => e.toJson()).toList()),
      'availability': jsonEncode(availabilityData),
    };

    Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentPage(profileData: profileData)));
  }

  // --- MAIN BUILD METHOD (UNCHANGED) ---
  @override
  Widget build(BuildContext context) {
    final inputDecoration = InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: primaryColor, width: 2)),
      filled: true, fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Your Profile (${_currentPage + 1}/4)', style: const TextStyle(color: Colors.white)),
        backgroundColor: primaryColor, elevation: 2,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: _currentPage > 0 ? IconButton(icon: const Icon(Icons.arrow_back_ios_new), onPressed: _previousPage) : null,
      ),
      body: Form(
        key: _formKey,
        child: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (page) => setState(() => _currentPage = page),
          children: [
            _buildBasicInfoPage(inputDecoration),
            _buildProfessionalInfoPage(inputDecoration),
            _buildDetailedInfoPage(inputDecoration),
            _buildAvailabilityAndUploadsPage(),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton(
          onPressed: _nextPage,
          style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor, padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
          ),
          child: Text(_currentPage == 3 ? 'Proceed to Final Step' : 'Next', style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  // --- HELPER METHOD FOR DATE PICKER (UNCHANGED) ---
  Future<void> _selectDate() async {
    FocusScope.of(context).requestFocus(FocusNode());
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: primaryColor, onPrimary: Colors.white, surface: Colors.white, onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  // Page 1: Basic Info (UNCHANGED)
  Widget _buildBasicInfoPage(InputDecoration inputDecoration) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Basic Information", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
          const SizedBox(height: 24),
          TextFormField(controller: _fullNameController, decoration: inputDecoration.copyWith(labelText: 'Full Name*'), validator: (value) => value!.isEmpty ? 'Please enter your full name' : null),
          const SizedBox(height: 16),
          InternationalPhoneNumberInput(
            onInputChanged: (PhoneNumber number) {
              _fullPhoneNumber = number.phoneNumber ?? '';
              _cleanPhoneNumber = number.parseNumber();
            },
            selectorConfig: const SelectorConfig(selectorType: PhoneInputSelectorType.DIALOG),
            initialValue: _phoneNumber,
            textFieldController: _phoneController,
            inputDecoration: inputDecoration.copyWith(labelText: 'Phone Number*', counterText: ""),
            keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Phone number is required';
              }
              final cleanLength = _cleanPhoneNumber.replaceAll(RegExp(r'\D'), '').length;
              if (cleanLength < 10 || cleanLength > 11) {
                return 'Please enter a valid 10 or 11 digit phone number';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _dobController,
            decoration: inputDecoration.copyWith(
              labelText: 'Date of Birth*',
              hintText: 'YYYY-MM-DD',
              suffixIcon: IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: _selectDate,
              ),
            ),
            readOnly: false,
            keyboardType: TextInputType.number,
            inputFormatters: [
              LengthLimitingTextInputFormatter(10),
              DateTextFormatter(),
            ],
            onTap: () {
              if (_dobController.text.isEmpty) {
                _selectDate();
              }
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter or select your date of birth';
              }
              if (value.length != 10) {
                return 'Date must be in YYYY-MM-DD format';
              }
              try {
                DateFormat('yyyy-MM-dd').parseStrict(value);
              } catch (e) {
                return 'Please enter a valid date (YYYY-MM-DD)';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          if (_stateCityData.isEmpty) const Center(child: CircularProgressIndicator())
          else ...[
            DropdownButtonFormField<String>(
              decoration: inputDecoration.copyWith(labelText: 'State*'), isExpanded: true, value: _selectedState,
              items: _stateCityData.keys.map((state) => DropdownMenuItem(value: state, child: Text(state))).toList(),
              onChanged: (value) => setState(() { _selectedState = value; _selectedCity = null; _cities = _stateCityData[value] ?? []; }),
              validator: (value) => value == null ? 'Please select a state' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: inputDecoration.copyWith(labelText: 'City*'), isExpanded: true, value: _selectedCity,
              items: _cities.map((city) => DropdownMenuItem(value: city, child: Text(city))).toList(),
              onChanged: _selectedState == null ? null : (value) => setState(() => _selectedCity = value),
              validator: (value) => value == null ? 'Please select a city' : null,
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(controller: _locationController, decoration: inputDecoration.copyWith(labelText: 'Full Address / Clinic Location', alignLabelWithHint: true), maxLines: 3),
        ],
      ),
    );
  }

  // Page 2: Professional Info (UNCHANGED)
  Widget _buildProfessionalInfoPage(InputDecoration inputDecoration) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Professional Details", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
          const SizedBox(height: 24),
          if (_isLoadingSpecialties) const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()))
          else if (_specialtyApiError != null) _buildApiErrorWidget(_specialtyApiError!, _fetchSpecialties)
          else TextFormField(
              controller: _specialtyDisplayController, readOnly: true,
              decoration: inputDecoration.copyWith(labelText: 'Primary Specialty*', suffixIcon: const Icon(Icons.search)),
              onTap: _showSpecialtySearchDialog,
              validator: (value) => (value == null || value.isEmpty) ? 'Please select a specialty' : null,
            ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            decoration: inputDecoration.copyWith(labelText: 'Primary Degree*'), isExpanded: true, value: _selectedDegree,
            items: [
              ..._medicalDegrees.map((degree) => DropdownMenuItem(value: degree, child: Text(degree))),
              const DropdownMenuItem(value: 'Other', child: Text('Other (Please specify)'))
            ],
            onChanged: (value) => setState(() {
              _selectedDegree = value; _showOtherDegreeField = (value == 'Other');
              if (value != 'Other') _otherDegreeController.clear();
            }),
            validator: (value) => value == null ? 'Please select a degree' : null,
          ),
          if (_showOtherDegreeField) Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: TextFormField(
              controller: _otherDegreeController, decoration: inputDecoration.copyWith(labelText: 'Please specify degree*'),
              validator: (value) => (_showOtherDegreeField && (value == null || value.trim().isEmpty)) ? 'Degree is required' : null,
            ),
          ),
          const SizedBox(height: 16),
          if (_isLoadingHospitals) const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()))
          else if (_hospitalApiError != null) _buildApiErrorWidget(_hospitalApiError!, _fetchHospitals)
          else DropdownButtonFormField<String>(
              decoration: inputDecoration.copyWith(labelText: 'Hospital Name*'), isExpanded: true, value: _selectedHospital,
              items: [
                ..._hospitalList.map((hospital) => DropdownMenuItem(value: hospital, child: Text(hospital))),
                const DropdownMenuItem(value: 'Other', child: Text('Other (Please specify)'))
              ],
              onChanged: (value) => setState(() {
                _selectedHospital = value; _showOtherHospitalField = (value == 'Other');
                if (value != 'Other') _hospitalNameController.clear();
              }),
              validator: (value) => value == null ? 'Please select a hospital' : null,
            ),
          if (_showOtherHospitalField) Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: TextFormField(
              controller: _hospitalNameController, decoration: inputDecoration.copyWith(labelText: 'Please specify hospital name*'),
              validator: (value) => (_showOtherHospitalField && (value == null || value.trim().isEmpty)) ? 'Hospital name is required' : null,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(controller: _experienceController, decoration: inputDecoration.copyWith(labelText: 'Years of Experience*'), keyboardType: TextInputType.number, validator: (value) => value!.isEmpty ? 'Experience is required' : null),
          const SizedBox(height: 16),
          TextFormField(
            controller: _feesController,
            decoration: inputDecoration.copyWith(labelText: 'Consultation Fees (INR)*'),
            keyboardType: TextInputType.number,
            validator: (value) => (value == null || value.isEmpty) ? 'Consultation fees are required' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _aboutController, decoration: inputDecoration.copyWith(labelText: 'About You*', alignLabelWithHint: true),
            maxLines: 4, validator: (value) => (value == null || value.trim().isEmpty) ? 'Please write a brief bio' : null,
          ),
        ],
      ),
    );
  }

  // --- MODIFIED: The build method for Page 3 is updated ---
  // Page 3: Detailed Info
  Widget _buildDetailedInfoPage(InputDecoration inputDecoration) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Detailed Information", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
          const SizedBox(height: 24),
          _buildDynamicListSection(title: "Education*", items: _educationEntries, itemBuilder: (entry) => Text("${entry.degree} from ${entry.college} (${entry.year})"), onAdd: () => _showEducationDialog()),
          const SizedBox(height: 20),
          _buildDynamicListSection(title: "Registrations*", items: _registrationEntries, itemBuilder: (entry) => Text("${entry.council} - ${entry.number} (${entry.year})"), onAdd: () => _showRegistrationDialog()),
          const SizedBox(height: 20),
          // --- MODIFIED: Pass the new controller and inputDecoration to the widget ---
          _buildMultiSelectChipSection(
            title: "Other Specializations",
            chips: _specializations,
            isLoading: _isLoadingOtherSpecializations,
            apiError: _otherSpecializationsApiError,
            onRetry: _fetchOtherSpecializations,
            onAdd: _showMultiSelectSpecializationDialog,
            controller: _otherSpecializationInputController, // Pass the controller
            inputDecoration: inputDecoration, // Pass the decoration style
          ),
          const SizedBox(height: 20),
          _buildChipInputSection(title: "Services Offered", chips: _services, inputDecoration: inputDecoration, controller: _servicesInputController),
          const SizedBox(height: 20),
          _buildChipInputSection(title: "Procedures Performed", chips: _procedures, inputDecoration: inputDecoration, controller: _proceduresInputController),
          const SizedBox(height: 20),
          TextFormField(controller: _achievementsController, decoration: inputDecoration.copyWith(labelText: 'Achievements & Awards', alignLabelWithHint: true), maxLines: 4),
        ],
      ),
    );
  }

  // Page 4: Availability & Uploads (UNCHANGED)
  Widget _buildAvailabilityAndUploadsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Availability & Identity", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryColor)),
          const SizedBox(height: 24),
          const Text('Weekly Availability', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          Wrap(spacing: 8.0, children: _availableDays.keys.map((day) => FilterChip(label: Text(day), selected: _availableDays[day]!, onSelected: (bool selected) => setState(() => _availableDays[day] = selected), selectedColor: primaryColor.withOpacity(0.2),)).toList()),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            ElevatedButton(onPressed: () async { final time = await showTimePicker(context: context, initialTime: _startTime ?? TimeOfDay.now()); if (time != null) setState(() => _startTime = time); }, child: Text(_startTime != null ? 'From: ${_startTime!.format(context)}' : 'Select Start Time')),
            ElevatedButton(onPressed: () async { final time = await showTimePicker(context: context, initialTime: _endTime ?? TimeOfDay.now()); if (time != null) setState(() => _endTime = time); }, child: Text(_endTime != null ? 'To: ${_endTime!.format(context)}' : 'Select End Time')),
          ]),
          const Divider(height: 40),
          const Text('Your Profile Picture cannot be removed or changed once saved*', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 20),
          Center(child: GestureDetector(onTap: _pickProfileImage, child: CircleAvatar(radius: 60, backgroundColor: Colors.grey.shade200, backgroundImage: _profileImageFile != null ? FileImage(_profileImageFile!) : null, child: _profileImageFile == null ? const Icon(Icons.add_a_photo, size: 50, color: Colors.grey) : null))),
          const SizedBox(height: 30),
          const Text('Verification Documents*', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
            child: Column(children: [
              if (_documentFiles.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 20.0), child: Text('Add identification like aadhaar card, pan card, etc.')),
              ..._documentFiles.map((file) => Card(
                elevation: 1, margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                    leading: const Icon(Icons.description, color: primaryColor),
                    title: Text(file.path.split('/').last, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => setState(() => _documentFiles.remove(file)))),
              )),
              const SizedBox(height: 8),
              Center(child: ElevatedButton.icon(icon: const Icon(Icons.attach_file), label: const Text('Select Documents'), onPressed: _pickDocuments, style: ElevatedButton.styleFrom(foregroundColor: primaryColor, backgroundColor: Colors.white, side: const BorderSide(color: primaryColor)))),
            ]),
          ),
        ],
      ),
    );
  }

  // --- DIALOGS AND HELPER WIDGETS ---

  // UNCHANGED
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
              List<String> searchResult = [];
              if (query.isNotEmpty) {
                for (var item in _otherSpecializationOptions) {
                  if (item.toLowerCase().contains(query.toLowerCase())) {
                    searchResult.add(item);
                  }
                }
              } else {
                searchResult.addAll(_otherSpecializationOptions);
              }
              setStateDialog(() {
                filteredOptions = searchResult;
              });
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
                      decoration: const InputDecoration(labelText: 'Search', hintText: 'Search for specializations...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(25.0)))),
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
                                  if (!tempSelected.contains(option)) {
                                    tempSelected.add(option);
                                  }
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
      setState(() {
        _specializations = result;
      });
    }
  }

  // UNCHANGED
  Future<void> _showSpecialtySearchDialog() async {
    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        final TextEditingController searchController = TextEditingController();
        List<String> filteredList = List.from(_specialtyList);

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Search Primary Specialty'),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      controller: searchController,
                      autofocus: true,
                      decoration: const InputDecoration(hintText: 'Type to search...', prefixIcon: Icon(Icons.search), border: OutlineInputBorder()),
                      onChanged: (value) {
                        setStateDialog(() {
                          filteredList = _specialtyList.where((spec) => spec.toLowerCase().contains(value.toLowerCase())).toList();
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: filteredList.length,
                        itemBuilder: (BuildContext context, int index) {
                          final specialty = filteredList[index];
                          return ListTile(title: Text(specialty), onTap: () => Navigator.of(context).pop(specialty));
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(context).pop())],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        _selectedSpecialty = result;
        _specialtyDisplayController.text = result;
      });
    }
  }

  // UNCHANGED
  Widget _buildApiErrorWidget(String error, VoidCallback onRetry) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), border: Border.all(color: Colors.red.shade300), borderRadius: BorderRadius.circular(8)),
      child: Column(
        children: [
          Text('Could not load data. Please check your connection.', style: TextStyle(color: Colors.red.shade900)),
          if (kDebugMode) Text('\nError: $error', style: TextStyle(color: Colors.red.shade700, fontSize: 12)),
          const SizedBox(height: 8),
          ElevatedButton.icon(icon: const Icon(Icons.refresh), onPressed: onRetry, label: const Text('Try Again'))
        ],
      ),
    );
  }

  // UNCHANGED
  Widget _buildDynamicListSection<T>({required String title, required List<T> items, required Widget Function(T item) itemBuilder, required VoidCallback onAdd}) {
    final cleanTitle = title.replaceAll('*', '');

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
          child: Column(children: [
            if (items.isEmpty) Padding(padding: const EdgeInsets.all(16.0), child: Text("No ${cleanTitle.toLowerCase()} added yet.")),
            ListView.builder(
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: items.length,
                itemBuilder: (context, index) => Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                        title: itemBuilder(items[index]),
                        trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.red),
                            onPressed: () => setState(() => items.removeAt(index)))))),
            const SizedBox(height: 8),
            OutlinedButton.icon(icon: const Icon(Icons.add), label: Text("Add $cleanTitle"), onPressed: onAdd)
          ]))
    ]);
  }

  // --- MODIFIED: The MultiSelectChipSection now accepts a controller and decoration to show a text field ---
  Widget _buildMultiSelectChipSection({
    required String title,
    required List<String> chips,
    required bool isLoading,
    required String? apiError,
    required VoidCallback onRetry,
    required VoidCallback onAdd,
    TextEditingController? controller,
    InputDecoration? inputDecoration,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()))
          else if (apiError != null)
            _buildApiErrorWidget(apiError, onRetry)
          else ...[
              if (chips.isEmpty) const Padding(padding: EdgeInsets.only(bottom: 8.0), child: Text("No items selected.", style: TextStyle(color: Colors.grey)))
              else Wrap(spacing: 6.0, runSpacing: 0.0, children: chips.map((chip) => Chip(label: Text(chip), onDeleted: () => setState(() => chips.remove(chip)))).toList()),
              const SizedBox(height: 8),
              Center(child: OutlinedButton.icon(icon: const Icon(Icons.add_circle_outline), label: const Text("Select From List"), onPressed: onAdd)),

              // --- MODIFIED: Add a text field for custom input if a controller is provided ---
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
            ],
        ]),
      )
    ]);
  }

  // UNCHANGED
  Widget _buildChipInputSection({required String title, required List<String> chips, required InputDecoration inputDecoration, required TextEditingController controller}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (chips.isEmpty) const Padding(padding: EdgeInsets.only(bottom: 8.0), child: Text("No items added yet.", style: TextStyle(color: Colors.grey)))
            else Wrap(spacing: 6.0, runSpacing: 0.0, children: chips.map((chip) => Chip(label: Text(chip), onDeleted: () => setState(() => chips.remove(chip)))).toList()),
            const SizedBox(height: 8),
            TextFormField(
                controller: controller,
                decoration: inputDecoration.copyWith(labelText: 'Type and press Enter to add', hintText: 'e.g., General Checkup'),
                onFieldSubmitted: (value) {
                  if (value.trim().isNotEmpty && !chips.contains(value.trim())) {
                    setState(() {
                      chips.add(value.trim());
                      controller.clear();
                    });
                  }
                })
          ]))
    ]);
  }

  // UNCHANGED
  Future<void> _showEducationDialog() async {
    final degreeCtrl = TextEditingController();
    final collegeCtrl = TextEditingController();
    final yearCtrl = TextEditingController();
    return showDialog(
        context: context,
        builder: (context) => AlertDialog(
            title: const Text('Add Education'),
            content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: degreeCtrl, decoration: const InputDecoration(labelText: 'Degree*')),
              TextField(controller: collegeCtrl, decoration: const InputDecoration(labelText: 'College*')),
              TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'Year of Completion*'), keyboardType: TextInputType.number)
            ])),
            actions: [
              TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(context).pop()),
              ElevatedButton(
                  child: const Text('Save'),
                  onPressed: () {
                    if (degreeCtrl.text.isNotEmpty && collegeCtrl.text.isNotEmpty && yearCtrl.text.isNotEmpty) {
                      setState(() => _educationEntries.add(EducationEntry(degree: degreeCtrl.text, college: collegeCtrl.text, year: yearCtrl.text)));
                      Navigator.of(context).pop();
                    }
                  })
            ]));
  }

  // UNCHANGED
  Future<void> _showRegistrationDialog() async {
    final councilCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    final yearCtrl = TextEditingController();
    return showDialog(
        context: context,
        builder: (context) => AlertDialog(
            title: const Text('Add Registration'),
            content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: councilCtrl, decoration: const InputDecoration(labelText: 'Medical Council*')),
              TextField(controller: numberCtrl, decoration: const InputDecoration(labelText: 'Registration Number*')),
              TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: 'Year*'), keyboardType: TextInputType.number)
            ])),
            actions: [
              TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(context).pop()),
              ElevatedButton(
                  child: const Text('Save'),
                  onPressed: () {
                    if (councilCtrl.text.isNotEmpty && numberCtrl.text.isNotEmpty && yearCtrl.text.isNotEmpty) {
                      setState(() => _registrationEntries.add(RegistrationEntry(council: councilCtrl.text, number: numberCtrl.text, year: yearCtrl.text)));
                      Navigator.of(context).pop();
                    }
                  })
            ]));
  }
}