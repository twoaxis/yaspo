import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/organization_settings/organization_settings_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/more/row_item.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/staff/staff_screen.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/students/students_screen.dart';

class OrganizationOptionsList extends StatelessWidget {
  const OrganizationOptionsList({super.key});

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> optionsData = [
      {
        "icon": Icons.groups,
        "title": 'Students',
        "permission": Permission.MANAGE_STUDENTS,
        "page": const StudentsScreen(),
      },
      {
        "icon": Icons.shield,
        "title": 'Staff',
        "permission": Permission.MANAGE_STAFF,
        "page": const StaffScreen(),
      },
      {
        "icon": Icons.settings,
        "title": "Organization Settings",
        "permission": Permission.MANAGE_TENANT,
        "page": const OrganizationSettingsScreen(),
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
