import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/create_edit_quiz_screen.dart';
import 'package:yaspo_mobile/ui/common/options/option_tile.dart';
import 'package:yaspo_mobile/ui/common/options/options_item.dart';

class QuizWidget extends StatelessWidget {
  const QuizWidget({
    super.key,
    required this.quiz,
    required this.onDelete,
    required this.onRefresh,
  });

  final Quiz quiz;
  final VoidCallback onDelete;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quiz.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${quiz.questionsCount ?? 0} Questions • ${quiz.totalPoints} Points',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              quiz.isPublished ? 'Published' : 'Draft',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: quiz.isPublished
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.tertiary,
              ),
            ),
            const SizedBox(width: 8),
            BlocBuilder<UserCubit, User?>(
              builder: (context, user) {
                if (user == null) return const SizedBox.shrink();
                if (!user.permissions.contains(Permission.EDUCATOR)) {
                  return const SizedBox.shrink();
                }
                return OptionsItem(
                  iconKey: Key('${quiz.id}-options'),
                  options: [
                    OptionTile(
                      optionKey: Key('${quiz.id}-delete'),
                      label: 'Delete Quiz',
                      icon: Icons.delete,
                      onTap: () async {
                        var confirm = await showCustomDialog(
                          context: context,
                          title: 'Are you sure you want to delete this quiz?',
                          message: 'This action cannot be undone.',
                          confirmText: 'Delete',
                        );
                        if (confirm == null || !confirm.$1) return;
                        try {
                          await GetIt.I<QuizService>().deleteQuiz(quiz.id);
                          onDelete();
                          if (context.mounted) {
                            showTimedModalNotice(
                              context: context,
                              duration: const Duration(seconds: 3),
                              icon: Icons.check_circle_outline,
                              iconColor: Theme.of(context).colorScheme.tertiary,
                              text: 'Quiz deleted successfully',
                              onComplete: (_) {},
                            );
                          }
                        } catch (_) {
                          if (context.mounted) {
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
                      },
                    ),
                    OptionTile(
                      optionKey: Key("${quiz.id}-update"),
                      label: 'Update Quiz',
                      icon: Icons.edit_outlined,
                      onTap: () async {
                        var result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CreateEditQuizScreen(quiz: quiz),
                          ),
                        );
                        if (result == true && context.mounted) {
                          onRefresh();
                        }
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
