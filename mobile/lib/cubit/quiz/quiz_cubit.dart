import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';

class QuizCubit extends Cubit<List<Quiz>> {
  QuizCubit() : super([]);

  void setQuizzes(List<Quiz> quizzes) {
    emit(quizzes);
  }

  void updateQuiz(Quiz quiz) {
    var index = state.indexWhere((q) => q.id == quiz.id);
    if (index != -1) {
      var newList = List<Quiz>.from(state);
      newList[index] = quiz;
      emit(newList);
    }
  }
}
