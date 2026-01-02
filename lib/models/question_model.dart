// This file is the single source of truth for the Question data model.

class Question {
  final int id;
  final String category;
  final String questionText;
  final DateTime createdAt;
  // You can add other fields here later if needed, like 'answerText', 'doctorName', etc.

  Question({
    required this.id,
    required this.category,
    required this.questionText,
    required this.createdAt,
  });

  // The factory fromJson is also part of the model's responsibility.
  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: int.parse(json['id'].toString()),
      questionText: json['question_text'] ?? 'No question text provided',
      category: json['category'] ?? 'Uncategorized',
      // Ensure your backend sends `created_at` in a format that DateTime.parse can handle (like ISO 8601).
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}