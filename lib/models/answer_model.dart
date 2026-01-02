import 'dart:convert';

// Helper function to decode JSON string into a list of Answer objects
List<Answer> answerFromJson(String str) =>
    List<Answer>.from(json.decode(str).map((x) => Answer.fromJson(x)));

class Answer {
  final int id;
  final String category;
  final String questionText;
  final String answerText;
  final DateTime answeredAt;

  Answer({
    required this.id,
    required this.category,
    required this.questionText,
    required this.answerText,
    required this.answeredAt,
  });

  // Factory constructor to create an Answer from a JSON object
  factory Answer.fromJson(Map<String, dynamic> json) => Answer(
    id: json["id"],
    category: json["category"],
    questionText: json["question_text"],
    // Handle potentially null answer text, though our query won't return nulls
    answerText: json["answer_text"] ?? 'No answer provided',
    answeredAt: DateTime.parse(json["answered_at"]),
  );
}