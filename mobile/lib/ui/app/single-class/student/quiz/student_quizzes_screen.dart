import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/cubit/quiz/quiz_list_cubit.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/quiz/quiz_card.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class StudentQuizzesScreen extends StatefulWidget {
  const StudentQuizzesScreen({super.key});

  @override
  State<StudentQuizzesScreen> createState() => _StudentQuizzesScreenState();
}

class _StudentQuizzesScreenState extends State<StudentQuizzesScreen> {
  late QuizListCubit _quizListCubit;
  bool loading = false;
  bool error = false;

  @override
  void initState() {
    super.initState();
    _quizListCubit = QuizListCubit();
    _fetchQuizzes();
  }

  @override
  void dispose() {
    _quizListCubit.close();
    super.dispose();
  }

  Future<void> _fetchQuizzes() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = false;
    });

    try {
      var quizzes = await GetIt.I<QuizService>().getQuizzes();
      if (mounted) {
        _quizListCubit.setQuizzes(quizzes);
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = true);
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quizzes'),
        centerTitle: false,
      ),
      body: BlocProvider.value(
        value: _quizListCubit,
        child: BlocBuilder<QuizListCubit, List<Quiz>>(
          builder: (context, quizzes) {
            if (loading && quizzes.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (error && quizzes.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Failed to load quizzes',
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _fetchQuizzes,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            var upcoming = quizzes.where((q) => !(q.hasTaken ?? false) && (q.isPublished)).toList();
            var completed = quizzes.where((q) => (q.hasTaken ?? false) && (q.isPublished)).toList();

            if (upcoming.isEmpty && completed.isEmpty) {
              return const Center(child: Text('No quizzes available'));
            }

            return RefreshIndicator(
              onRefresh: _fetchQuizzes,
              child: ListView(
                padding: const EdgeInsets.all(fullscreenSpacing),
                children: [
                  if (upcoming.isNotEmpty) ...[
                    Text(
                      'Upcoming Quizzes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...upcoming.map((q) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: QuizCard(quiz: q),
                        )),
                    const SizedBox(height: 24),
                  ],
                  if (completed.isNotEmpty) ...[
                    Text(
                      'Completed Quizzes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...completed.map((q) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: QuizCard(quiz: q),
                        )),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
