// lib/doctor_listing_page.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Import the model you just created.
import 'package:docpro/models/doctor_profile_model.dart';

// --- Define the color palette from your HomePage ---
const Color kPrimaryColor = Color(0xFF022FA7); // Dark Blue
const Color kSecondaryColor = Color(0xFF4AE8C4); // Mint/Light Teal
const Color kBackgroundColor = Color(0xFFFFFFFF); // White
const Color kDarkTextColor = Colors.black87;
const Color kSubtleTextColor = Colors.black54;

class DoctorListingPage extends StatefulWidget {
  const DoctorListingPage({super.key});

  @override
  State<DoctorListingPage> createState() => _DoctorListingPageState();
}

class _DoctorListingPageState extends State<DoctorListingPage> {
  final TextEditingController _searchController = TextEditingController();

  // --- Mock Data ---
  final List<DoctorProfile> _allDoctors = [
    DoctorProfile(name: 'Dr. Sarah Jenkins', specialty: 'Cardiologist', hospital: 'City General Hospital', imageUrl: 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?q=80&w=2070', rating: 4.9),
    DoctorProfile(name: 'Dr. Michael Lee', specialty: 'Neurologist', hospital: 'Central Medical Center', imageUrl: 'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?q=80&w=2070', rating: 4.8),
    DoctorProfile(name: 'Dr. Emily White', specialty: 'Pediatrician', hospital: 'St. Jude\'s Children\'s Hospital', imageUrl: 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?q=80&w=1964', rating: 4.9),
    DoctorProfile(name: 'Dr. David Green', specialty: 'Orthopedics', hospital: 'MetroHealth Clinic', imageUrl: 'https://images.unsplash.com/photo-1594824476967-48c8b964273f?q=80&w=1887', rating: 4.7),
    DoctorProfile(name: 'Dr. Jessica Brown', specialty: 'Dermatologist', hospital: 'City General Hospital', imageUrl: 'https://plus.unsplash.com/premium_photo-1661764878654-3d0822434411?q=80&w=1887', rating: 4.8),
    DoctorProfile(name: 'Dr. Chris Wilson', specialty: 'Cardiologist', hospital: 'Central Medical Center', imageUrl: 'https://images.unsplash.com/photo-1537368910025-700350fe46c7?q=80&w=2070', rating: 4.6),
  ];

  List<DoctorProfile> _filteredDoctors = [];
  String? _selectedFilter;

  @override
  void initState() {
    super.initState();
    _filteredDoctors = _allDoctors;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _filterDoctors();
  }

  void _onFilterSelected(String? specialty) {
    setState(() {
      _selectedFilter = specialty;
    });
    _filterDoctors();
  }

  void _filterDoctors() {
    final searchQuery = _searchController.text.toLowerCase();
    setState(() {
      _filteredDoctors = _allDoctors.where((doctor) {
        final nameMatch = doctor.name.toLowerCase().contains(searchQuery);
        final specialtyMatch = _selectedFilter == null || doctor.specialty == _selectedFilter;
        return nameMatch && specialtyMatch;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    // A list of unique specialties for the filter chips
    final specialties = _allDoctors.map((d) => d.specialty).toSet().toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        iconTheme: const IconThemeData(color: kDarkTextColor),
        backgroundColor: kBackgroundColor,
        elevation: 1,
        title: _buildSearchBar(),
        titleSpacing: 0,
      ),
      body: Column(
        children: [
          // Filter Chips
          _buildFilterBar(specialties),
          // Results List
          Expanded(
            child: _filteredDoctors.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _filteredDoctors.length,
              itemBuilder: (context, index) {
                return _DoctorProfileCard(doctor: _filteredDoctors[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      autofocus: true,
      decoration: InputDecoration(
        hintText: 'Search by doctor\'s name...',
        border: InputBorder.none,
        hintStyle: GoogleFonts.lato(color: kSubtleTextColor),
      ),
      style: GoogleFonts.lato(color: kDarkTextColor, fontSize: 18),
    );
  }

  Widget _buildFilterBar(List<String> specialties) {
    return Container(
      color: kBackgroundColor,
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
      child: SizedBox(
        height: 36,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _buildFilterChip(null, 'All'), // "All" filter
            ...specialties.map((spec) => _buildFilterChip(spec, spec)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String? value, String label) {
    final bool isSelected = _selectedFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) => _onFilterSelected(selected ? value : null),
        labelStyle: GoogleFonts.lato(
          color: isSelected ? Colors.white : kPrimaryColor,
          fontWeight: FontWeight.w600,
        ),
        backgroundColor: Colors.grey[200],
        selectedColor: kPrimaryColor,
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No doctors found',
            style: GoogleFonts.lato(fontSize: 18, color: kSubtleTextColor),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters.',
            style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor),
          ),
        ],
      ),
    );
  }
}

class _DoctorProfileCard extends StatelessWidget {
  final DoctorProfile doctor;

  const _DoctorProfileCard({required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundImage: NetworkImage(doctor.imageUrl),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold, color: kDarkTextColor),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doctor.specialty,
                        style: GoogleFonts.lato(fontSize: 14, color: kPrimaryColor, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        doctor.hospital,
                        style: GoogleFonts.lato(fontSize: 13, color: kSubtleTextColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      '${doctor.rating} Rating',
                      style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.bold, color: kDarkTextColor),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: () {
                    // Action to view full profile
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Viewing profile for ${doctor.name}...')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kSecondaryColor,
                    foregroundColor: kDarkTextColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('View Profile', style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}