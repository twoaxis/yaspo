import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/students/bulk_import_students_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/add_student_screen.dart';
import 'package:yaspo_mobile/util/plan_util.dart';

class StudentsHeader extends StatelessWidget {
  const StudentsHeader({super.key, this.classId = 'single'});
  final String classId;

  @override
  Widget build(BuildContext context) {
    var user = context.watch<UserCubit>().state;
    var studentsCount = context.watch<StudentCubit>().state.length;
    var limitReached = PlanUtil.hasReachedStudentLimit(user?.tenant?.plan, studentsCount);

    return Row(
      children: [
        IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.onSurface,
            size: 25,
          ),
        ),
        Text(
          'Students',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const Spacer(),
        IconButton(
          icon: Icon(
            Icons.upload_file_outlined,
            size: 32,
            color: limitReached ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5) : Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: limitReached ? null : () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BulkImportStudentsScreen()),
            );
          },
        ),
        IconButton(
          icon: Icon(
            Icons.add,
            size: 32,
            color: limitReached ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5) : Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: limitReached ? null : () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddStudentScreen()),
            );
          },
        ),
      ],
    );
  }
}
