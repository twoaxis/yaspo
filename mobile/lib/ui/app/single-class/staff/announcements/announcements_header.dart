import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/announcements/add_announcement_screen.dart';

class AnnouncementsHeader extends StatelessWidget {
  final Function addAnnouncement;

  const AnnouncementsHeader({super.key, required this.addAnnouncement});


  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Announcements',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: colorScheme.onPrimary,
          ),
        ),
        BlocBuilder<UserCubit, User?>(
          builder: (context, user) {
            if (user?.permissions.contains(Permission.EDUCATOR) ??
                false) {
              return IconButton(
                icon: Icon(
                  Icons.add,
                  size: 32,
                  color: colorScheme.onPrimary,
                ),
                onPressed: () async {
                  var newAnnouncement = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AddAnnouncementScreen()),
                  );

                  if (newAnnouncement != null) {
                    addAnnouncement(newAnnouncement);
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
}
