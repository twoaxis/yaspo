import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/cubit/student/quiz/quiz_session_state.dart';

class QuizSessionCubit extends Cubit<QuizSessionState> {
  QuizSessionCubit() : super(QuizSessionInitial());

  final _quizService = GetIt.I<QuizService>();

  Future<void> startSession(String quizId) async {
    emit(QuizSessionLoading());
    try {
      var session = await _quizService.startQuizSession(quizId);
      emit(QuizSessionLoaded(session: session));
    } catch (e) {
      emit(QuizSessionError(e.toString()));
    }
  }

  void selectAnswer(String questionId, String answerId) {
    if (state is QuizSessionLoaded) {
      var currentState = state as QuizSessionLoaded;
      var updatedAnswers = Map<String, String>.from(currentState.answers);
      updatedAnswers[questionId] = answerId;
      // We clear error when user interacts
      emit(currentState.copyWithClearError(answers: updatedAnswers));
    }
  }

  void nextQuestion() {
    if (state is QuizSessionLoaded) {
      var currentState = state as QuizSessionLoaded;
      if (currentState.currentQuestionIndex < currentState.session.questions.length - 1) {
        emit(currentState.copyWithClearError(currentQuestionIndex: currentState.currentQuestionIndex + 1));
      }
    }
  }

  void previousQuestion() {
    if (state is QuizSessionLoaded) {
      var currentState = state as QuizSessionLoaded;
      if (currentState.currentQuestionIndex > 0) {
        emit(currentState.copyWithClearError(currentQuestionIndex: currentState.currentQuestionIndex - 1));
      }
    }
  }

  Future<void> submit() async {
    if (state is QuizSessionLoaded) {
      var currentState = state as QuizSessionLoaded;
      // Set isSubmitting to true, keeping other state
      emit(currentState.copyWithClearError(isSubmitting: true));

      try {
        var submissionAnswers = currentState.answers.entries.map((entry) {
          var question = currentState.session.questions.firstWhere((q) => q.id == entry.key);
          var answerIndex = question.answers.indexWhere((a) => a.id == entry.value);
          return {
            'question_id': entry.key,
            'selected_answer_index': answerIndex,
          };
        }).toList();

        var result = await _quizService.submitQuiz(currentState.session.id, submissionAnswers);
        emit(QuizSessionSubmitted(result));
      } catch (e) {
        // Here we revert to QuizSessionLoaded with error message and isSubmitting false
        emit(currentState.copyWithError(
          isSubmitting: false,
          error: e.toString(),
        ));
      }
    }
  }
}
