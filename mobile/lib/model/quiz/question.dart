class Question {
  final String? id;
  final String title;
  final int type;
  final String? modelAnswer;
  final int correctAnswerIndex;
  final int points;
  final List<Answer> answers;

  Question({
    this.id,
    required this.title,
    this.type = 0,
    this.modelAnswer,
    required this.correctAnswerIndex,
    required this.points,
    required this.answers,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      title: json['title'] ?? '',
      type: json['type'] ?? 0,
      modelAnswer: json['model_answer'],
      correctAnswerIndex: json['correct_answer_index'] ?? 0,
      points: json['points'] ?? 1,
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
      'type': type,
      if (modelAnswer != null) 'model_answer': modelAnswer,
      'correct_answer': correctAnswerIndex,
      'points': points,
      'answers': type == 0 ? answers.map((e) => e.text).toList() : ["placeholder", "placeholder"],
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
