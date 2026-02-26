import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';

class QuizListCubit extends Cubit<List<Quiz>> {
  QuizListCubit() : super([]);

  void setQuizzes(List<Quiz> quizzes) {
    emit(quizzes);
  }
}
