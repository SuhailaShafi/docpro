class Patient {
  final int id; // The primary key from the patients table (e.g., 1, 2, 3)
  final String patientId; // The user_id from the patients table, as a String
  final String name;
  final String imageUrl;
  final DateTime lastVisit;
  final String primaryConcern;

  Patient({
    required this.id,
    required this.patientId,
    required this.name,
    required this.imageUrl,
    required this.lastVisit,
    required this.primaryConcern,
  });

  // This factory constructor is now perfectly in sync with the final PHP script
  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: int.tryParse(json['id'].toString()) ?? 0,

      // --- THE FIX ---
      // The 'patientId' key from PHP holds the user_id. We convert it to a string for safety.
      patientId: json['patientId']?.toString() ?? 'N/A',

      name: json['name'] ?? 'Unknown Patient',
      imageUrl: json['imageUrl'] ?? 'https://receptionist.askmydok.com/app_backend/default-avatar.png',

      // Use tryParse for safety to prevent crashes from invalid date formats
      lastVisit: DateTime.tryParse(json['lastVisit'] ?? '') ?? DateTime.now(),

      primaryConcern: json['primaryConcern'] ?? 'No concern listed',
    );
  }
}