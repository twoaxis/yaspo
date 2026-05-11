import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/create_edit_quiz_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/submissions/quiz_submissions_screen.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class QuizDetailsScreen extends StatefulWidget {
  const QuizDetailsScreen({super.key, required this.quiz, this.classId = 'single'});

  final Quiz quiz;
  final String classId;

  @override
  State<QuizDetailsScreen> createState() => _QuizDetailsScreenState();
}

class _QuizDetailsScreenState extends State<QuizDetailsScreen> {
  late Quiz quiz;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    quiz = widget.quiz;
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => loading = true);
    try {
      var updatedQuiz = await GetIt.I<QuizService>().getQuiz(
        quiz.id,
        widget.classId,
      );
      if (mounted) {
        setState(() {
          quiz = updatedQuiz;
        });
      }
    } catch (_) {
      // Keep old data if fail
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _deleteQuiz() async {
    var confirm = await showCustomDialog(
      context: context,
      title: 'Delete Quiz?',
      message: 'This action cannot be undone.',
      confirmText: 'Delete',
    );
    if (confirm == null || !confirm.$1) return;

    try {
      await GetIt.I<QuizService>().deleteQuiz(quiz.id, widget.classId);
      await GetIt.I<AnalyticsService>().trackEvent(
        'delete_quiz',
        parameters: {'status': 'success'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          text: 'Quiz deleted successfully',
          onComplete: (_) {
            Navigator.pop(context, true); // Pop to list and refresh
          },
        );
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'delete_quiz',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: 'Failed to delete quiz',
          onComplete: (_) {},
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var dateFormat = DateFormat('MMM dd, yyyy HH:mm');
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(
                        context,
                        true,
                      ), // Refresh list on return
                      icon: Icon(
                        Icons.arrow_back,
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Quiz Details',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: loading
                        ? QuizDetailsSkeleton()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                quiz.title,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildStatusBadge(context),
                              const SizedBox(height: 24),
                              _buildDetailRow(
                                'Total Points',
                                '${quiz.totalPoints}',
                              ),
                              const SizedBox(height: 12),
                              _buildDetailRow(
                                'Questions',
                                '${quiz.questions?.length ?? quiz.questionsCount ?? 0}',
                              ),
                              const SizedBox(height: 12),
                              _buildDetailRow(
                                'Time Limit',
                                '${quiz.timeLimitInMinutes} mins',
                              ),
                              const SizedBox(height: 12),
                              if (quiz.startsAt != null)
                                _buildDetailRow(
                                  'Starts At',
                                  dateFormat.format(quiz.startsAt!),
                                ),
                              const SizedBox(height: 12),
                              if (quiz.endsAt != null)
                                _buildDetailRow(
                                  'Ends At',
                                  dateFormat.format(quiz.endsAt!),
                                ),
                              const SizedBox(height: 32),
                              PrimaryButton(
                                text: 'View Submissions',
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => QuizSubmissionsScreen(
                                        quizId: quiz.id,
                                        classId: widget.classId,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              BlocBuilder<UserCubit, User?>(
                                builder: (context, user) {
                                  if (user?.permissions.contains(
                                        Permission.EDUCATOR,
                                      ) ??
                                      false) {
                                    return Column(
                                      children: [
                                        PrimaryButton(
                                          text: 'Update Quiz',
                                          enabled: !quiz.isPublished,
                                          onPressed: () async {
                                            var result = await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    CreateEditQuizScreen(
                                                      quiz: quiz,
                                                      classId: widget.classId,
                                                    ),
                                              ),
                                            );
                                            if (result == true) {
                                              _refresh();
                                            }
                                          },
                                          backgroundColor: Theme.of(
                                            context,
                                          ).colorScheme.secondary,
                                          textColor: Theme.of(
                                            context,
                                          ).colorScheme.onSecondary,
                                        ),
                                        const SizedBox(height: 16),
                                        PrimaryButton(
                                          text: 'Delete Quiz',
                                          onPressed: _deleteQuiz,
                                          backgroundColor: Colors.red,
                                          textColor: Colors.white,
                                        ),
                                      ],
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: quiz.isPublished
            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1)
            : Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: quiz.isPublished
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.tertiary,
        ),
      ),
      child: Text(
        quiz.isPublished ? 'Published' : 'Draft',
        style: TextStyle(
          color: quiz.isPublished
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.tertiary,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
