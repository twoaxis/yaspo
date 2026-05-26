import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/class_settings/class_settings_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/grade_sheets_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/meetings/meetings_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/more/row_item.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/quizzes_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff/staff_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/students_screen.dart';

class MoreOptionsList extends StatelessWidget {
  const MoreOptionsList({super.key, this.classId = 'single'});
  final String classId;

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> optionsData = [
      {
        "icon": Icons.groups,
        "title": 'Students',
        "permission": Permission.MANAGE_STUDENTS,
        "page": StudentsScreen(),
      },
      {
        "icon": Icons.list,
        "title": 'Quizzes',
        "permission": Permission.EDUCATOR,
        "page": QuizzesScreen(classId: classId),
      },
      {
        "icon": Icons.file_copy_outlined,
        "title": 'Grade Sheets',
        "permission": Permission.EDUCATOR,
        "page": GradeSheets(classId: classId),
      },
      {
        "icon": Icons.shield,
        "title": 'Staff',
        "permission": Permission.MANAGE_STAFF,
        "page": StaffScreen(),
      },
      {
        "icon": Icons.settings,
        "title": "Class Settings",
        "permission": Permission.MANAGE_TENANT,
        "page": ClassSettingsScreen(classId: classId),
      },
      {
        "icon": Icons.video_call,
        "title": "Meetings",
        "permission": null,
        "page": MeetingsScreen(classId: classId),
      },
    ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: BlocBuilder<UserCubit, User?>(
        builder: (context, user) {
          if (user == null) return const SizedBox.shrink();

          var filteredOptions = optionsData.where((option) {
            if (user.tenant?.type == TenantType.ORGANIZATION) {
              if (option['title'] == 'Students' || option['title'] == 'Staff') {
                return false;
              }
            }
            Permission? permission = option['permission'];
            if (permission == null) return true;
            return user.permissions.contains(permission);
          }).toList();

          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredOptions.length,
            separatorBuilder: (context, index) => Divider(
              color: Theme.of(context).colorScheme.outline,
              height: 2,
            ),
            itemBuilder: (context, index) {
              var option = filteredOptions[index];

              return RowItem(
                icon: option['icon'],
                title: option['title'],
                onTap: () {
                  var page = option['page'];
                  if (page == null) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => page),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
