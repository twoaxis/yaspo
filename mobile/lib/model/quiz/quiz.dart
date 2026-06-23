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
  final bool? autoGrade;
  final bool? showMarksAtEnd;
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
    this.autoGrade,
    this.showMarksAtEnd,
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
          ? DateTime.parse(json['starts_at'].toString().endsWith('Z') ? json['starts_at'] : "${json['starts_at']}Z").toLocal()
          : (json['start_time'] != null
                ? DateTime.parse(json['start_time'].toString().endsWith('Z') ? json['start_time'] : "${json['start_time']}Z").toLocal()
                : null),
      endsAt: json['ends_at'] != null
          ? DateTime.parse(json['ends_at'].toString().endsWith('Z') ? json['ends_at'] : "${json['ends_at']}Z").toLocal()
          : (json['end_time'] != null
                ? DateTime.parse(json['end_time'].toString().endsWith('Z') ? json['end_time'] : "${json['end_time']}Z").toLocal()
                : null),
      timeLimitInMinutes: json['time_limit_in_minutes'],
      autoGrade: json['auto_grade'],
      showMarksAtEnd: json['show_marks_at_end'],
      questions: (json['questions'] as List<dynamic>?)
          ?.map((e) => Question.fromJson(e))
          .toList(),
    );
  }
}
