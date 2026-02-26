import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';

class QuizListCubit extends Cubit<List<Quiz>> {
  QuizListCubit() : super([]);

  final _quizService = GetIt.I<QuizService>();

  Future<void> getQuizzes() async {
    try {
      var quizzes = await _quizService.getQuizzes();
      emit(quizzes);
    } catch (e) {
      // In case of error, we can emit an empty list or keep the old state.
      // Ideally we'd have a better error handling mechanism, but since this Cubit
      // is restricted to List<Quiz> state, we can't easily emit an error state.
      emit([]);
    }
  }
}
