import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';

class QuizSessionState {
  final Quiz quiz;
  final int currentQuestionIndex;
  final Map<String, int> answers;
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
    Map<String, int>? answers,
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
    var newAnswers = Map<String, int>.from(state.answers);
    newAnswers[questionId] = answerIndex;
    emit(state.copyWith(answers: newAnswers));
  }

  void setSubmitting(bool submitting) {
    emit(state.copyWith(submitting: submitting));
  }

  void setError(String? error) {
    emit(state.copyWith(error: error));
  }
}
