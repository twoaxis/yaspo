import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/cubit/quiz/quiz_cubit.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/quiz/quiz_card.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/quiz/quiz_session_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/quiz/quiz_result_screen.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class StudentQuizScreen extends StatefulWidget {
  const StudentQuizScreen({super.key, this.classId = 'single'});
  final String classId;

  @override
  State<StudentQuizScreen> createState() => _StudentQuizScreenState();
}

class _StudentQuizScreenState extends State<StudentQuizScreen> {
  bool loading = false;
  bool error = false;
  late QuizCubit _quizCubit;

  @override
  void initState() {
    super.initState();
    _quizCubit = QuizCubit();
    fetchQuizzes();
  }

  @override
  void dispose() {
    _quizCubit.close();
    super.dispose();
  }

  Future<void> fetchQuizzes() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = false;
    });

    try {
      var data = await GetIt.I<QuizService>().getQuizzes(widget.classId);
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_quizzes',
        parameters: {'type': 'student', 'status': 'success'},
      );
      if (mounted) {
        _quizCubit.setQuizzes(data.where((q) => q.isPublished).toList());
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_quizzes',
        parameters: {'type': 'student', 'status': 'failed'},
      );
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
    return BlocProvider.value(
      value: _quizCubit,
      child: Scaffold(
        appBar: AppBar(title: const Text('Quizzes')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
            child: RefreshIndicator(
              onRefresh: fetchQuizzes,
              color: colorScheme.primary,
              backgroundColor: Theme.of(context).colorScheme.surface,
              child: _buildContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<QuizCubit, List<Quiz>>(
      builder: (context, quizzes) {
        if (loading && quizzes.isEmpty) {
          return ListView.separated(
            itemCount: 10,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) => const QuizCardSkeleton(),
          );
        }

        if (error && quizzes.isEmpty) {
          return _buildMessage('''Failed to load quizzes.
Please try again later.''');
        }

        if (quizzes.isEmpty) {
          return _buildMessage("No quizzes available.");
        }

        var now = DateTime.now();
        var upcomingQuizzes = quizzes
            .where(
              (q) =>
                  !(q.hasTaken ?? false) &&
                  (q.endsAt == null || q.endsAt!.isAfter(now)),
            )
            .toList();
        var completedQuizzes = quizzes
            .where((q) => q.hasTaken ?? false)
            .toList();
        var missedQuizzes = quizzes
            .where(
              (q) =>
                  !(q.hasTaken ?? false) &&
                  q.endsAt != null &&
                  q.endsAt!.isBefore(now),
            )
            .toList();

        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            if (upcomingQuizzes.isNotEmpty) ...[
              const SectionHeader(title: 'Upcoming Quizzes'),
              ...upcomingQuizzes.map(
                (q) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: QuizCard(quiz: q, onTap: () => _onQuizTap(context, q)),
                ),
              ),
            ],
            if (completedQuizzes.isNotEmpty) ...[
              const SectionHeader(title: 'Completed Quizzes'),
              ...completedQuizzes.map(
                (q) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: QuizCard(quiz: q, onTap: () => _onQuizTap(context, q)),
                ),
              ),
            ],
            if (missedQuizzes.isNotEmpty) ...[
              const SectionHeader(title: 'Missed Quizzes'),
              ...missedQuizzes.map(
                (q) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: QuizCard(
                    quiz: q,
                    onTap: () =>
                        {}, // Disable tapping for missed quizzes if they can't be taken
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  void _onQuizTap(BuildContext context, Quiz quiz) {
    if (quiz.hasTaken ?? false) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => QuizResultScreen(
            quizId: quiz.id,
            quizTitle: quiz.title,
            classId: widget.classId,
          ),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => QuizSessionScreen(
            quiz: quiz,
            classId: widget.classId,
          ),
        ),
      ).then((_) => fetchQuizzes());
    }
  }

  Widget _buildMessage(String message) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
