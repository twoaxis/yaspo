import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/announcement_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/announcement/announcement.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/common/options/option_tile.dart';
import 'package:yaspo_mobile/ui/common/options/options_item.dart';
import 'package:yaspo_mobile/ui/common/notice/show_alert_dialog.dart';
import 'package:yaspo_mobile/util/time_format.dart';

class AnnouncementWidget extends StatelessWidget {
  const AnnouncementWidget({
    super.key,
    required this.announcement,
    required this.onDelete,
    this.classId = 'single',
  });

  final Announcement announcement;
  final VoidCallback onDelete;
  final String classId;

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
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  child: Image.asset(
                    "assets/images/profile_picture.png",
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        announcement.authorName,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        formatTimeAgo(createdAt: announcement.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    BlocBuilder<UserCubit, User?>(
                      builder: (BuildContext context, User? user) {
                        if (user == null) {
                          return const SizedBox.shrink();
                        }
                        if (user.permissions.contains(Permission.EDUCATOR)) {
                          return OptionsItem(
                            iconKey: Key("${announcement.id}-options"),
                            options: [
                              OptionTile(
                                optionKey: Key("${announcement.id}-delete"),
                                label: 'Delete Announcement',
                                icon: Icons.delete,
                                onTap: () async {
                                  var confirm = await showCustomDialog(
                                    context: context,
                                    title:
                                        "Are you sure you want to delete this announcement?",
                                    message: "This action cannot be undone.",
                                    confirmText: "Delete",
                                  );
                                  if (confirm == null || !confirm.$1) return;
                                  try {
                                    await GetIt.I<AnnouncementService>()
                                        .deleteAnnouncement(
                                          announcement.id,
                                          classId,
                                        );
                                    await GetIt.I<AnalyticsService>().trackEvent(
                                      'delete_announcements',
                                      parameters: {'status': 'success'},
                                    );
                                    onDelete();
                                    if (context.mounted) {
                                      showTimedModalNotice(
                                        context: context,
                                        duration: const Duration(seconds: 3),
                                        icon: Icons.check_circle_outline,
                                        iconColor: Theme.of(
                                          context,
                                        ).colorScheme.tertiary,
                                        text: "Announcement deleted successfully",
                                        onComplete: (_) {},
                                      );
                                    }
                                  } catch (e) {
                                    await GetIt.I<AnalyticsService>().trackEvent(
                                      'delete_announcements',
                                      parameters: {'status': 'failed'},
                                    );
                                    if (context.mounted) {
                                      showTimedModalNotice(
                                        context: context,
                                        duration: const Duration(seconds: 3),
                                        icon: Icons.error_outline_outlined,
                                        iconColor: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        text: "Failed to delete announcement",
                                        onComplete: (_) {},
                                      );
                                    }
                                  }
                                },
                              ),
                            ],
                          );
                        }
                        return SizedBox();
                      },
                    ),
                    if (announcement.isPending)
                      Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: Icon(
                          Icons.schedule_rounded,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              announcement.content,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
