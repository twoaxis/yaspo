import 'package:yaspo_mobile/model/quiz/question.dart';

class QuizSession {
  final String id;
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  final List<Question> questions;

  QuizSession({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.questions,
  });

  factory QuizSession.fromJson(Map<String, dynamic> json) {
    return QuizSession(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      startTime: DateTime.parse(json['start_time']),
      endTime: DateTime.parse(json['end_time']),
      questions: (json['questions'] as List<dynamic>)
          .map((e) => Question.fromJson(e))
          .toList(),
    );
  }
}
