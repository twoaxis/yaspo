class QuizSession {
  final String id;
  final String title;
  final DateTime startTime;
  final DateTime endTime;
  final List<SessionQuestion> questions;

  QuizSession({
    required this.id,
    required this.title,
    required this.startTime,
    required this.endTime,
    required this.questions,
  });

  factory QuizSession.fromJson(Map<String, dynamic> json) {
    return QuizSession(
      id: json['id'],
      title: json['title'],
      startTime: DateTime.parse(json['start_time']),
      endTime: DateTime.parse(json['end_time']),
      questions: (json['questions'] as List)
          .map((e) => SessionQuestion.fromJson(e))
          .toList(),
    );
  }
}

class SessionQuestion {
  final String id;
  final String title;
  final List<SessionAnswer> answers;

  SessionQuestion({
    required this.id,
    required this.title,
    required this.answers,
  });

  factory SessionQuestion.fromJson(Map<String, dynamic> json) {
    return SessionQuestion(
      id: json['id'],
      title: json['title'],
      answers: (json['answers'] as List)
          .map((e) => SessionAnswer.fromJson(e))
          .toList(),
    );
  }
}

class SessionAnswer {
  final String id;
  final String text;

  SessionAnswer({
    required this.id,
    required this.text,
  });

  factory SessionAnswer.fromJson(Map<String, dynamic> json) {
    return SessionAnswer(
      id: json['id'],
      text: json['text'],
    );
  }
}

class QuizScore {
  final int score;
  final int totalPoints;

  QuizScore({
    required this.score,
    required this.totalPoints,
  });

  factory QuizScore.fromJson(Map<String, dynamic> json) {
    return QuizScore(
      score: json['score'],
      totalPoints: json['total_points'],
    );
  }
}
