import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/student/quiz/quiz_list_cubit.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/quiz/quiz_session_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/quiz/quiz_result_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class StudentQuizListScreen extends StatelessWidget {
  const StudentQuizListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => QuizListCubit()..getQuizzes(),
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Quizzes'),
            automaticallyImplyLeading: false,
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Upcoming'),
                Tab(text: 'Completed'),
              ],
            ),
          ),
          body: BlocBuilder<QuizListCubit, List<Quiz>>(
            builder: (context, quizzes) {
              var upcoming = quizzes.where((q) => !(q.hasTaken ?? false)).toList();
              var completed = quizzes.where((q) => q.hasTaken ?? false).toList();

              // We can check if loading? But Cubit<List<Quiz>> doesn't expose loading easily unless I check logic.
              // Assuming initial empty list might be loading or empty.
              // I'll just show list. If empty, show "No quizzes".

              return TabBarView(
                children: [
                  _QuizList(quizzes: upcoming, isCompleted: false),
                  _QuizList(quizzes: completed, isCompleted: true),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _QuizList extends StatelessWidget {
  final List<Quiz> quizzes;
  final bool isCompleted;

  const _QuizList({required this.quizzes, required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    if (quizzes.isEmpty) {
      return Center(
        child: Text(
          isCompleted ? 'No completed quizzes' : 'No upcoming quizzes',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(fullscreenSpacing),
      itemCount: quizzes.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        var quiz = quizzes[index];
        return Card(
          child: ListTile(
            title: Text(quiz.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              isCompleted
                  ? 'Completed'
                  : 'Due: ${quiz.endsAt != null ? quiz.endsAt.toString() : 'No due date'}',
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              if (isCompleted) {
                // Navigate to result screen to show score
                 Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuizResultScreen(quizId: quiz.id),
                  ),
                );
              } else {
                // Start quiz
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuizSessionScreen(quizId: quiz.id),
                  ),
                ).then((_) {
                  // Refresh list when coming back
                  if (context.mounted) {
                    context.read<QuizListCubit>().getQuizzes();
                  }
                });
              }
            },
          ),
        );
      },
    );
  }
}
