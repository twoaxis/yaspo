import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/announcement_service.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/enums/permission.dart';
import 'package:yaspo_staff/model/announcement/announcement.dart';
import 'package:yaspo_staff/model/option/option_data.dart';
import 'package:yaspo_staff/model/user/user.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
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
                      OptionData(
                        key: Key("${announcement.id}-delete"),
                        label: 'Delete Announcement',
                        icon: Icons.delete,
                        confirmTitle: 'Delete Announcement',
                        confirmMessage:
                            'Are you sure you want to delete this announcement?',
                        confirmActionText: 'Delete',
                        onTap: () async {
                          await GetIt.I<AnnouncementService>()
                              .deleteAnnouncement(
                                announcementId: announcement.id,
                              );
                          onDelete();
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
