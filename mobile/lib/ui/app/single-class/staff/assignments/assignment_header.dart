import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/create_assignment_screen.dart';

class AssignmentHeader extends StatelessWidget {
  const AssignmentHeader({super.key, required this.createAssignment, this.classId = 'single'});
  final Function createAssignment;
  final String classId;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Assignments',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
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
                  var newAssignment = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CreateAssignmentScreen(classId: classId)),
                  );

                  if (newAssignment != null) {
                    createAssignment(newAssignment);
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
