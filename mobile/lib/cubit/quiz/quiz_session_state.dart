import 'package:yaspo_mobile/model/quiz/quiz_session.dart';
import 'package:yaspo_mobile/model/quiz/quiz_result.dart';

class QuizSessionState {
  final bool loading;
  final String? quizId;
  final QuizSession? session;
  final int currentQuestionIndex;
  final Map<String, int> answers;
  final bool submitting;
  final QuizResult? result;
  final String? error;

  const QuizSessionState({
    this.loading = false,
    this.quizId,
    this.session,
    this.currentQuestionIndex = 0,
    this.answers = const {},
    this.submitting = false,
    this.result,
    this.error,
  });

  QuizSessionState copyWith({
    bool? loading,
    String? quizId,
    QuizSession? session,
    int? currentQuestionIndex,
    Map<String, int>? answers,
    bool? submitting,
    QuizResult? result,
    String? error,
  }) {
    return QuizSessionState(
      loading: loading ?? this.loading,
      quizId: quizId ?? this.quizId,
      session: session ?? this.session,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      submitting: submitting ?? this.submitting,
      result: result ?? this.result,
      error: error ?? this.error,
    );
  }
}
