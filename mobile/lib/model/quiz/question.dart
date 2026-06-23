class Question {
  final String? id;
  final String title;
  final int correctAnswerIndex;
  final int points;
  final int type; // 0 = MCQ, 1 = Written
  final String? modelAnswer;
  final List<Answer> answers;

  Question({
    this.id,
    required this.title,
    required this.correctAnswerIndex,
    required this.points,
    this.type = 0,
    this.modelAnswer,
    required this.answers,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      title: json['title'] ?? '',
      correctAnswerIndex: json['correct_answer_index'] ?? 0,
      points: json['points'] ?? 1,
      type: json['type'] ?? 0,
      modelAnswer: json['model_answer'],
      answers:
          (json['answers'] as List<dynamic>?)
              ?.map((e) => Answer.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'correct_answer': correctAnswerIndex,
      'points': points,
      'type': type,
      if (modelAnswer != null) 'model_answer': modelAnswer,
      'answers': answers.map((e) => e.text).toList(),
    };
  }
}

class Answer {
  final String? id;
  final String text;

  Answer({this.id, required this.text});

  factory Answer.fromJson(Map<String, dynamic> json) {
    return Answer(id: json['id'], text: json['text'] ?? '');
  }
}
