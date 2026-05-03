import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/assignment_header.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/assignment_widget.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key, this.classId = 'single'});
  final String classId;

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  bool loading = false;
  bool error = false;
  List<Assignment> assignments = [];

  @override
  void initState() {
    super.initState();
    fetchAssignments();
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
        'fetch_assignment',
        parameters: {'type': 'staff', 'status': 'success'},
      );
      if (mounted) {
        setState(() {
          assignments = data;
        });
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_assignment',
        parameters: {'type': 'staff', 'status': 'failed'},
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

  void _createAssignment(Assignment assignment) async {
    setState(() {
      assignments.insert(0, assignment);
    });
    await GetIt.I<AnalyticsService>().trackEvent(
      'create_assignment',
      parameters: {'status': 'success'},
    );
  }

  void _updateAssignment(Assignment updatedAssignment) async {
    var assignmentIndex = assignments.indexWhere(
      (s) => s.id == updatedAssignment.id,
    );
    if (assignmentIndex != -1) {
      setState(() {
        assignments[assignmentIndex] = updatedAssignment;
      });
    }
    await GetIt.I<AnalyticsService>().trackEvent(
      'update_assignment',
      parameters: {'status': 'success'},
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
        child: Column(
          children: [
            AssignmentHeader(createAssignment: _createAssignment, classId: widget.classId),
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
    );
  }

  Widget _buildContent() {
    if (loading && assignments.isEmpty) {
      return ListView.separated(
        itemCount: 10,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) => const AssignmentSkeleton(),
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
                  "No assignments yet. Create one!",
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
      padding: const EdgeInsets.only(bottom: 16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: assignments.length,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        var assignment = assignments[index];
        return AssignmentWidget(
          assignment: assignment,
          classId: widget.classId,
          onDelete: () {
            setState(() {
              assignments.removeWhere((a) => a.id == assignment.id);
            });
          },
          onUpdate: _updateAssignment,
        );
      },
    );
  }
}
