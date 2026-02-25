import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/assignment/assignment_cubit.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/assignment/assignment_card.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/assignment/student_assignment_header.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AssignmentScreen extends StatelessWidget {
  const AssignmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AssignmentCubit()..loadAssignments(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              StudentAssignmentHeader(),
              const SizedBox(height: 16),
              Expanded(
                child: BlocBuilder<AssignmentCubit, AssignmentState>(
                  builder: (context, state) {
                    List<Assignment> assignments = [];
                    if (state is AssignmentLoaded) {
                      assignments = state.assignments;
                    } else if (state is AssignmentSubmitting) {
                      assignments = state.assignments;
                    } else if (state is AssignmentSubmissionSuccess) {
                      assignments = state.assignments;
                    } else if (state is AssignmentSubmissionError) {
                      assignments = state.assignments;
                    }

                    if (state is AssignmentLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (state is AssignmentError) {
                      return Center(child: Text('Error: ${state.message}'));
                    }

                    if (assignments.isEmpty) {
                       return const Center(child: Text('No assignments yet.'));
                    }

                    return RefreshIndicator(
                      onRefresh: () => context.read<AssignmentCubit>().loadAssignments(),
                      child: ListView.separated(
                        itemCount: assignments.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          return AssignmentCard(assignment: assignments[index]);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
