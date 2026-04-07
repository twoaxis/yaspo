import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/create_edit_quiz_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/quiz_widget.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class QuizzesScreen extends StatefulWidget {
  const QuizzesScreen({super.key, this.classId = 'single'});
  final String classId;

  @override
  State<QuizzesScreen> createState() => _QuizzesScreenState();
}

class _QuizzesScreenState extends State<QuizzesScreen> {
  bool loading = false;
  bool error = false;
  List<Quiz> quizzes = [];

  @override
  void initState() {
    super.initState();
    fetchQuizzes();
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
        parameters: {'type': 'staff', 'status': 'success'},
      );
      if (mounted) {
        setState(() {
          quizzes = data;
        });
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_quizzes',
        parameters: {'type': 'staff', 'status': 'failed'},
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
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: fetchQuizzes,
                  color: colorScheme.primary,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.onSurface,
            size: 25,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Quizzes',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const Spacer(),
        BlocBuilder<UserCubit, User?>(
          builder: (context, user) {
            if (user?.permissions.contains(Permission.EDUCATOR) ?? false) {
              return IconButton(
                icon: Icon(
                  Icons.add,
                  size: 32,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                onPressed: () async {
                  var result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateEditQuizScreen(classId: widget.classId),
                    ),
                  );

                  if (result == true && context.mounted) {
                    fetchQuizzes();
                  }
                },
              );
            }
            return const SizedBox();
          },
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (loading && quizzes.isEmpty) {
      return ListView.separated(
        itemCount: 10,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) => const QuizSkeleton(),
      );
    }

    if (error && quizzes.isEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Text(
                  "Failed to load quizzes.\nPlease try again later.",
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

    if (quizzes.isEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Text(
                  "No quizzes yet. Create one!",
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

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: quizzes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        var quiz = quizzes[index];
        return QuizWidget(
          quiz: quiz,
          onRefresh: fetchQuizzes,
          classId: widget.classId,
        );
      },
    );
  }
}
