import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/cubit/quiz/quiz_session_state.dart';
import 'package:yaspo_mobile/model/quiz/quiz_submission_answer.dart';

class QuizSessionCubit extends Cubit<QuizSessionState> {
  QuizSessionCubit() : super(const QuizSessionState());

  final QuizService _quizService = GetIt.I<QuizService>();

  Future<void> startQuiz(String quizId) async {
    emit(state.copyWith(loading: true, error: null, quizId: quizId));
    try {
      var session = await _quizService.startQuiz(quizId);
      emit(state.copyWith(loading: false, session: session));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  void nextQuestion() {
    if (state.session != null && state.currentQuestionIndex < state.session!.questions.length - 1) {
      emit(state.copyWith(currentQuestionIndex: state.currentQuestionIndex + 1));
    }
  }

  void previousQuestion() {
    if (state.currentQuestionIndex > 0) {
      emit(state.copyWith(currentQuestionIndex: state.currentQuestionIndex - 1));
    }
  }

  void selectAnswer(String questionId, int answerIndex) {
    var newAnswers = Map<String, int>.from(state.answers);
    newAnswers[questionId] = answerIndex;
    emit(state.copyWith(answers: newAnswers));
  }

  Future<void> submitQuiz() async {
    if (state.session == null || state.quizId == null) return;
    emit(state.copyWith(submitting: true, error: null));
    try {
      var answersList = state.answers.entries
          .map((e) => QuizSubmissionAnswer(
                questionId: e.key,
                selectedAnswerIndex: e.value,
              ))
          .toList();

      var result = await _quizService.submitQuiz(state.quizId!, answersList);
      emit(state.copyWith(submitting: false, result: result));
    } catch (e) {
      emit(state.copyWith(submitting: false, error: e.toString()));
    }
  }
}
