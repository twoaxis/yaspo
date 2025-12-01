import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/announcement_service.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/enums/permission.dart';
import 'package:yaspo_staff/model/announcement/announcement.dart';
import 'package:yaspo_staff/model/user/user.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/util/time_format.dart';

class AnnouncementBody extends StatelessWidget {
  const AnnouncementBody({
    super.key,
    required this.announcement,
    required this.onDelete,
  });

  final Announcement announcement;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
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
                      color: colorScheme.onPrimary,
                    ),
                  ),
                  Text(
                    formatTimeAgo(createdAt: announcement.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
            BlocBuilder<UserCubit, User?>(
              builder: (BuildContext context, User? user) {
                if (user?.permissions.contains(Permission.EDUCATOR) ??
                    false) {
                  return PopupMenuButton<String>(
                    key: Key("${announcement.id}-options"),
                    icon: Icon(
                      Icons.more_vert,
                      size: 24,
                      color: colorScheme.onPrimary,
                    ),
                    color: Colors.white,
                    position: PopupMenuPosition.under,
                    onSelected: (value) async {
                      if (value == 'delete') {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Delete Announcement'),
                            content: const Text(
                              'Are you sure you want to delete this announcement?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          try {
                            await GetIt.I<AnnouncementService>()
                                .deleteAnnouncement(
                                  announcementId: announcement.id,
                                );
                            onDelete();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Announcement deleted successfully',
                                  ),
                                  backgroundColor: Colors.green,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'Sorry: Failed to delete announcement',
                                  ),
                                  backgroundColor: colorScheme.primary,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          }
                        }
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        key: Key("${announcement.id}-delete"),
                        value: 'delete',
                        child: Text(
                          'Delete',
                          style: TextStyle(
                            color: colorScheme.onPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ],
                  );
                }
                return SizedBox();
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          announcement.content,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: colorScheme.onPrimary,
          ),
        ),
      ],
    );
  }
}
