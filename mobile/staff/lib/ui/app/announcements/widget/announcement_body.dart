import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/announcement_service.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/enums/permission.dart';
import 'package:yaspo_staff/model/announcement/announcement.dart';
import 'package:yaspo_staff/model/user/user.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/common/options/option_tile.dart';
import 'package:yaspo_staff/ui/common/options/options_item.dart';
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
                if (user!.permissions.contains(Permission.EDUCATOR)) {
                  return OptionsItem(
                    iconKey: Key("${announcement.id}-options"),
                    options: [
                      OptionTile(
                        optionKey: Key("${announcement.id}-delete"),
                        label: 'Delete Announcement',
                        icon: Icons.delete,
                        onTap: () async {
                          final navigator = Navigator.of(
                            context,
                            rootNavigator: true,
                          );

                          final confirm = await showDialog<bool>(
                            context: navigator.context,
                            builder: (_) => AlertDialog(
                              title: Text("Delete Announcement"),
                              content: Text(
                                "Are you sure you want to delete this announcement",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    navigator.pop(false);
                                    navigator.pop();
                                  },
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    navigator.pop(true);
                                    navigator.pop();
                                  },
                                  child: Text("Delete"),
                                ),
                              ],
                            ),
                          );
                          if (confirm != true) return;
                          try {
                            await GetIt.I<AnnouncementService>()
                                .deleteAnnouncement(
                                  announcementId: announcement.id,
                                );
                            onDelete();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Delete Announcement completed',
                                  ),
                                  backgroundColor: colorScheme.tertiary,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Failed to complete Delete Announcement',
                                  ),
                                  backgroundColor: colorScheme.primary,
                                  behavior: SnackBarBehavior.floating,
                                ),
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
