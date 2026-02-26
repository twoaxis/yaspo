class QuizNotFound implements Exception {
  final String message;
  QuizNotFound([this.message = 'Quiz not found']);
}

class QuizUpdateFailed implements Exception {
  final String message;
  QuizUpdateFailed([this.message = 'Quiz update failed']);
}
