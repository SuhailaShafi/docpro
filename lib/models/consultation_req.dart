enum ConsultationStatus { Pending, Accepted, Completed, Cancelled }

class ConsultationRequest {
  final String patientName;
  final String patientImageUrl;
  final String consultationType; // e.g., "Video", "Chat"
  final String reason;
  final DateTime requestedAt;
  final ConsultationStatus status;

  ConsultationRequest({
    required this.patientName,
    required this.patientImageUrl,
    required this.consultationType,
    required this.reason,
    required this.requestedAt,
    required this.status,
  });
}