// Simple data model for an education entry
class EducationEntry {
  final String degree;
  final String college;
  final String year;

  EducationEntry({required this.degree, required this.college, required this.year});

  // Method to convert the object to a JSON-compatible Map
  Map<String, dynamic> toJson() => {
    'degree': degree,
    'college': college,
    'year': year,
  };
}