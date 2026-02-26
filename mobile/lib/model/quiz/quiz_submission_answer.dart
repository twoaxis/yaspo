class QuizSubmissionAnswer {
  final String questionId;
  final int selectedAnswerIndex;

  QuizSubmissionAnswer({
    required this.questionId,
    required this.selectedAnswerIndex,
  });

  Map<String, dynamic> toJson() {
    return {
      'question_id': questionId,
      'selected_answer_index': selectedAnswerIndex,
    };
  }
}
