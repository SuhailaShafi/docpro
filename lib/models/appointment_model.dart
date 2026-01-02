// lib/models/appointment_model.dart

class Appointment {
  final int id;
  final int doctorId;
  final String patientId; // The patient_id from your table
  final String patientName;
  final int patientAge;
  final String patientPhone;
  final String patientCity;
  final String patientState;
  final String patientAddress;
  final String status;
  final DateTime appointmentDateTime; // Combined date and time

  // Helper to get patient initials for the avatar, since there is no image
  String get patientInitials {
    if (patientName.isEmpty) return '?';
    final names = patientName.split(' ').where((s) => s.isNotEmpty);
    if (names.length > 1) {
      return names.first[0].toUpperCase() + names.last[0].toUpperCase();
    } else if (names.isNotEmpty) {
      return names.first[0].toUpperCase();
    }
    return '?';
  }

  Appointment({
    required this.id,
    required this.doctorId,
    required this.patientId,
    required this.patientName,
    required this.patientAge,
    required this.patientPhone,
    required this.patientCity,
    required this.patientState,
    required this.patientAddress,
    required this.status,
    required this.appointmentDateTime,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    // Combine the date and time strings from the API into one DateTime object
    final dateTimeString = '${json['appointment_date']} ${json['appointment_time']}';

    return Appointment(
      id: int.tryParse(json['id'].toString()) ?? 0,
      doctorId: int.tryParse(json['doctor_id'].toString()) ?? 0,
      patientId: json['patient_id'].toString(),
      patientName: json['patient_name'] ?? 'N/A',
      patientAge: int.tryParse(json['patient_age'].toString()) ?? 0,
      patientPhone: json['patient_phone'] ?? 'N/A',
      patientCity: json['patient_city'] ?? 'N/A',
      patientState: json['patient_state'] ?? 'N/A',
      patientAddress: json['patient_address'] ?? 'N/A',
      status: json['status'] ?? 'N/A',
      appointmentDateTime: DateTime.tryParse(dateTimeString) ?? DateTime.now(),
    );
  }
}