import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';

class QuizSessionState {
  final Quiz quiz;
  final int currentQuestionIndex;
  final Map<String, dynamic> answers;
  final bool submitting;
  final String? error;

  QuizSessionState({
    required this.quiz,
    this.currentQuestionIndex = 0,
    this.answers = const {},
    this.submitting = false,
    this.error,
  });

  QuizSessionState copyWith({
    int? currentQuestionIndex,
    Map<String, dynamic>? answers,
    bool? submitting,
    String? error,
  }) {
    return QuizSessionState(
      quiz: quiz,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      submitting: submitting ?? this.submitting,
      error: error,
    );
  }
}

class QuizSessionCubit extends Cubit<QuizSessionState> {
  QuizSessionCubit(Quiz quiz) : super(QuizSessionState(quiz: quiz));

  void nextQuestion() {
    if (state.currentQuestionIndex < state.quiz.questions!.length - 1) {
      emit(
        state.copyWith(currentQuestionIndex: state.currentQuestionIndex + 1),
      );
    }
  }

  void previousQuestion() {
    if (state.currentQuestionIndex > 0) {
      emit(
        state.copyWith(currentQuestionIndex: state.currentQuestionIndex - 1),
      );
    }
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < state.quiz.questions!.length) {
      emit(state.copyWith(currentQuestionIndex: index));
    }
  }

  void answerQuestion(String questionId, int answerIndex) {
    var newAnswers = Map<String, dynamic>.from(state.answers);
    var existingVal = newAnswers[questionId];
    var currentAnswer = (existingVal is Map) ? Map<String, dynamic>.from(existingVal) : <String, dynamic>{};
    currentAnswer['selectedAnswerIndex'] = answerIndex;
    newAnswers[questionId] = currentAnswer;
    emit(state.copyWith(answers: newAnswers));
  }

  void answerWrittenQuestion(String questionId, String text) {
    var newAnswers = Map<String, dynamic>.from(state.answers);
    var existingVal = newAnswers[questionId];
    var currentAnswer = (existingVal is Map) ? Map<String, dynamic>.from(existingVal) : <String, dynamic>{};
    currentAnswer['writtenAnswer'] = text;
    newAnswers[questionId] = currentAnswer;
    emit(state.copyWith(answers: newAnswers));
  }

  void setSubmitting(bool submitting) {
    emit(state.copyWith(submitting: submitting));
  }

  void setError(String? error) {
    emit(state.copyWith(error: error));
  }
}
