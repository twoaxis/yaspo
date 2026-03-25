import 'package:yaspo_mobile/model/quiz/question.dart';

class Quiz {
  final String id;
  final String title;
  final int totalPoints;
  final bool isPublished;
  final int? questionsCount;
  final bool? hasTaken;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int? timeLimitInMinutes;
  final List<Question>? questions;

  Quiz({
    required this.id,
    required this.title,
    required this.totalPoints,
    required this.isPublished,
    this.questionsCount,
    this.hasTaken,
    this.startsAt,
    this.endsAt,
    this.timeLimitInMinutes,
    this.questions,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      totalPoints: json['total_points'] ?? 0,
      isPublished: json['is_published'] ?? false,
      questionsCount: json['questions_count'],
      hasTaken: json['has_taken'],
      startsAt: json['starts_at'] != null
          ? DateTime.parse(json['starts_at'])
          : (json['start_time'] != null
                ? DateTime.parse(json['start_time'])
                : null),
      endsAt: json['ends_at'] != null
          ? DateTime.parse(json['ends_at'])
          : (json['end_time'] != null
                ? DateTime.parse(json['end_time'])
                : null),
      timeLimitInMinutes: json['time_limit_in_minutes'],
      questions: (json['questions'] as List<dynamic>?)
          ?.map((e) => Question.fromJson(e))
          .toList(),
    );
  }
}
