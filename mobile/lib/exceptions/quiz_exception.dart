class QuizNotFound implements Exception {
  final String message;
  QuizNotFound([this.message = 'Quiz not found']);
}

class QuizUpdateFailed implements Exception {
  final String message;
  QuizUpdateFailed([this.message = 'Quiz update failed']);
}

class QuizAlreadyTaken implements Exception {
  final String message;
  QuizAlreadyTaken([this.message = 'Quiz already taken']);
}

class QuizAccessDenied implements Exception {
  final String message;
  QuizAccessDenied([this.message = 'Access denied']);
}
