import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/cubit/assignment/assignment_cubit.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/assignment/assignment_card.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/assignment/student_assignment_header.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AssignmentScreen extends StatefulWidget {
  const AssignmentScreen({super.key, this.classId = 'single'});
  final String classId;

  @override
  State<AssignmentScreen> createState() => _AssignmentScreenState();
}

class _AssignmentScreenState extends State<AssignmentScreen> {
  bool loading = false;
  bool error = false;
  late AssignmentCubit _assignmentCubit;

  @override
  void initState() {
    super.initState();
    _assignmentCubit = AssignmentCubit();
    fetchAssignments();
  }

  @override
  void dispose() {
    _assignmentCubit.close();
    super.dispose();
  }

  Future<void> fetchAssignments() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = false;
    });

    try {
      var data = await GetIt.I<AssignmentService>().getAssignment(widget.classId);
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_assignments',
        parameters: {'type': 'student', 'status': 'success'},
      );
      if (mounted) {
        _assignmentCubit.setAssignments(data);
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_assignments',
        parameters: {'type': 'student', 'status': 'failed'},
      );
      if (mounted) {
        setState(() => error = true);
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _assignmentCubit,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              StudentAssignmentHeader(classId: widget.classId),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: fetchAssignments,
                  color: colorScheme.primary,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    return BlocBuilder<AssignmentCubit, List<Assignment>>(
      builder: (context, assignments) {
        if (loading && assignments.isEmpty) {
          return ListView.separated(
            itemCount: 10,
            separatorBuilder: (_, _) => const SizedBox(height: 16),
            itemBuilder: (context, index) => const AssignmentCardSkeleton(),
          );
        }

        if (error && assignments.isEmpty) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Text(
                      "Failed to load assignments.\nPlease try again later.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.5),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        }

        if (assignments.isEmpty) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Text(
                      "No assignments yet.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.5),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        }

        return ListView.separated(
          itemCount: assignments.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            return AssignmentCard(assignment: assignments[index], classId: widget.classId);
          },
        );
      },
    );
  }
}
