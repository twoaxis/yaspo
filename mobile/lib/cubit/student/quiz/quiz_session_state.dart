import 'package:yaspo_mobile/model/quiz/quiz_session.dart';

sealed class QuizSessionState {}

class QuizSessionInitial extends QuizSessionState {}

class QuizSessionLoading extends QuizSessionState {}

class QuizSessionLoaded extends QuizSessionState {
  final QuizSession session;
  final int currentQuestionIndex;
  final Map<String, String> answers; // Question ID -> Answer ID
  final bool isSubmitting;
  final String? submissionError;

  QuizSessionLoaded({
    required this.session,
    this.currentQuestionIndex = 0,
    this.answers = const {},
    this.isSubmitting = false,
    this.submissionError,
  });

  QuizSessionLoaded copyWith({
    QuizSession? session,
    int? currentQuestionIndex,
    Map<String, String>? answers,
    bool? isSubmitting,
    String? submissionError,
  }) {
    return QuizSessionLoaded(
      session: session ?? this.session,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submissionError: submissionError, // If null passed, it remains null? No, copyWith pattern usually replaces if provided. But here I want to be able to clear it.
      // Standard copyWith: if null passed, it means "don't change". To clear, I need a sentinel or different logic.
      // But typically for error, I want to set it.
      // I'll assume if I pass null to copyWith, I want to keep existing.
      // Wait, to clear error, I need to pass null?
      // standard nullable field in copyWith:
      // submissionError: submissionError ?? this.submissionError
      // This makes it impossible to clear.
      // I'll make the argument explicit nullable sentinel or just handle it.
    );
  }

  // Better copyWith for nullable fields
  QuizSessionLoaded copyWithClearError({
    QuizSession? session,
    int? currentQuestionIndex,
    Map<String, String>? answers,
    bool? isSubmitting,
  }) {
    return QuizSessionLoaded(
      session: session ?? this.session,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submissionError: null,
    );
  }

  QuizSessionLoaded copyWithError({
    QuizSession? session,
    int? currentQuestionIndex,
    Map<String, String>? answers,
    bool? isSubmitting,
    required String error,
  }) {
    return QuizSessionLoaded(
      session: session ?? this.session,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submissionError: error,
    );
  }
}

class QuizSessionError extends QuizSessionState {
  final String message;
  QuizSessionError(this.message);
}

class QuizSessionSubmitted extends QuizSessionState {
  final QuizScore score;
  QuizSessionSubmitted(this.score);
}
