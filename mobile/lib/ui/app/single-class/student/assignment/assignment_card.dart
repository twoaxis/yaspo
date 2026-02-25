import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/assignment/assignment_cubit.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/assignment/assignment_details_screen.dart';

class AssignmentCard extends StatelessWidget {
  final Assignment assignment;

  const AssignmentCard({super.key, required this.assignment});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      child: ListTile(
        title: Text(assignment.title),
        subtitle: Text('Due: ${assignment.dueDate}'),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          final cubit = context.read<AssignmentCubit>();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BlocProvider.value(
                value: cubit,
                child: AssignmentDetailsScreen(assignment: assignment),
              ),
            ),
          );
        },
      ),
    );
  }
}
