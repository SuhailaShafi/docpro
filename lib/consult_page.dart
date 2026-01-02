// lib/consult_page.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Import the model you just created. Adjust the path if necessary.
import 'package:docpro/models/consultation_req.dart';

// --- Define the color palette from your HomePage ---
const Color kPrimaryColor = Color(0xFF022FA7); // Dark Blue
const Color kSecondaryColor = Color(0xFF4AE8C4); // Mint/Light Teal
const Color kBackgroundColor = Color(0xFFFFFFFF); // White
const Color kDarkTextColor = Colors.black87;
const Color kSubtleTextColor = Colors.black54;

class ConsultPage extends StatefulWidget {
  const ConsultPage({super.key});

  @override
  State<ConsultPage> createState() => _ConsultPageState();
}

class _ConsultPageState extends State<ConsultPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // --- Mock Data ---
  // In a real app, this data would come from a backend API.
  final List<ConsultationRequest> _allRequests = [
    ConsultationRequest(
        patientName: 'Jane Cooper',
        patientImageUrl: 'https://images.unsplash.com/photo-1580489944761-15a19d654956?q=80&w=1961',
        consultationType: 'Video Consultation',
        reason: 'Follow-up on blood pressure medication.',
        requestedAt: DateTime.now().subtract(const Duration(minutes: 15)),
        status: ConsultationStatus.Pending),
    ConsultationRequest(
        patientName: 'Robert Fox',
        patientImageUrl: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=1887',
        consultationType: 'Chat Consultation',
        reason: 'Sore throat and fever for 2 days.',
        requestedAt: DateTime.now().subtract(const Duration(hours: 1)),
        status: ConsultationStatus.Pending),
    ConsultationRequest(
        patientName: 'Annette Black',
        patientImageUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=1887',
        consultationType: 'Video Consultation',
        reason: 'Scheduled quarterly check-in.',
        requestedAt: DateTime.now().add(const Duration(hours: 3)),
        status: ConsultationStatus.Accepted),
    ConsultationRequest(
        patientName: 'Wade Warren',
        patientImageUrl: 'https://images.unsplash.com/photo-1607990281513-2c110a25bd8c?q=80&w=1887',
        consultationType: 'Video Consultation',
        reason: 'Review of recent lab results.',
        requestedAt: DateTime.now().add(const Duration(days: 1)),
        status: ConsultationStatus.Accepted),
    ConsultationRequest(
        patientName: 'Esther Howard',
        patientImageUrl: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=1964',
        consultationType: 'Chat Consultation',
        reason: 'General consultation',
        requestedAt: DateTime.now().subtract(const Duration(days: 2)),
        status: ConsultationStatus.Completed),
  ];

  late List<ConsultationRequest> _pendingRequests;
  late List<ConsultationRequest> _upcomingAppointments;
  late List<ConsultationRequest> _history;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Filter the requests into the correct lists
    _pendingRequests = _allRequests.where((r) => r.status == ConsultationStatus.Pending).toList();
    _upcomingAppointments = _allRequests.where((r) => r.status == ConsultationStatus.Accepted).toList();
    _history = _allRequests.where((r) => r.status == ConsultationStatus.Completed || r.status == ConsultationStatus.Cancelled).toList();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // A slightly off-white background
      appBar: AppBar(
        backgroundColor: kBackgroundColor,
        elevation: 1,
        shadowColor: Colors.grey.withOpacity(0.3),
        iconTheme: const IconThemeData(color: kDarkTextColor),
        title: Text(
          'Consultations',
          style: GoogleFonts.lato(
            color: kPrimaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: kPrimaryColor,
          labelColor: kPrimaryColor,
          unselectedLabelColor: kSubtleTextColor,
          labelStyle: GoogleFonts.lato(fontWeight: FontWeight.bold),
          unselectedLabelStyle: GoogleFonts.lato(),
          tabs: const [
            Tab(text: 'NEW REQUESTS'),
            Tab(text: 'UPCOMING'),
            Tab(text: 'HISTORY'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildConsultationList(_pendingRequests, 'No new consultation requests.'),
          _buildConsultationList(_upcomingAppointments, 'No upcoming appointments.'),
          _buildConsultationList(_history, 'No consultation history found.'),
        ],
      ),
    );
  }

  Widget _buildConsultationList(List<ConsultationRequest> requests, String emptyMessage) {
    if (requests.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.mark_chat_read_outlined, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(emptyMessage, style: GoogleFonts.lato(fontSize: 16, color: kSubtleTextColor)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        return _ConsultationCard(request: requests[index]);
      },
    );
  }
}

// A dedicated widget for the Consultation request card.
class _ConsultationCard extends StatelessWidget {
  final ConsultationRequest request;

  const _ConsultationCard({required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: kBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: NetworkImage(request.patientImageUrl),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.patientName,
                        style: GoogleFonts.lato(fontSize: 17, fontWeight: FontWeight.bold, color: kDarkTextColor),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        request.consultationType,
                        style: GoogleFonts.lato(fontSize: 14, color: kSubtleTextColor),
                      ),
                    ],
                  ),
                ),
                if (request.status == ConsultationStatus.Pending)
                  Icon(Icons.new_releases, color: Colors.orangeAccent),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              request.reason,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.lato(fontSize: 14, color: kDarkTextColor, height: 1.4),
            ),
            const Divider(height: 24),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    switch (request.status) {
      case ConsultationStatus.Pending:
        return Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton(
              onPressed: () { /* Handle Decline */ },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Decline'),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: () { /* Handle Accept */ },
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: kBackgroundColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Accept'),
            ),
          ],
        );
      case ConsultationStatus.Accepted:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Confirmed for: ${request.requestedAt.hour}:${request.requestedAt.minute.toString().padLeft(2, '0')}',
              style: GoogleFonts.lato(color: Colors.green.shade700, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: () { /* Handle Start Consult */ },
              icon: const Icon(Icons.video_call, size: 20),
              label: const Text('Start Consult'),
              style: ElevatedButton.styleFrom(
                backgroundColor: kSecondaryColor,
                foregroundColor: kDarkTextColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        );
      case ConsultationStatus.Completed:
        return Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 8),
            Text(
              'Consultation Completed',
              style: GoogleFonts.lato(color: kSubtleTextColor, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            TextButton(
              onPressed: () { /* Handle View Summary */ },
              child: const Text('View Summary'),
              style: TextButton.styleFrom(foregroundColor: kPrimaryColor),
            )
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}