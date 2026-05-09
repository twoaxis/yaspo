import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/student_widget.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/students_header.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  bool loading = false;
  bool error = false;

  @override
  void initState() {
    super.initState();
    fetchStudents();
  }

  Future<void> fetchStudents() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = false;
    });

    try {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_students',
        parameters: {'status': 'success'},
      );
      var data = await GetIt.I<StudentService>().getStudents();
      if (mounted) {
        context.read<StudentCubit>().setStudents(data);
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_students',
        parameters: {'status': 'failed'},
      );
      if (mounted) setState(() => error = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              StudentsHeader(),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: fetchStudents,
                  color: Theme.of(context).colorScheme.primary,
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
    var students = context.watch<StudentCubit>().state;
    students.sort(
      (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );

    if (loading && students.isEmpty) {
      return ListView.separated(
        itemCount: 10,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) => const MemberSkeleton(),
      );
    }

    if ((error || students.isEmpty) && !loading) {
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Text(
                error
                    ? 'Failed to load students. Please try again.'
                    : 'No students available.',
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline,
          width: 1,
        ),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: students.length,
        separatorBuilder: (context, index) =>
            Divider(color: Theme.of(context).colorScheme.outline, height: 2),
        itemBuilder: (context, index) {
          var student = students[index];
          return StudentWidget(
            student: student,
            onDelete: () {
              context.read<StudentCubit>().deleteStudent(student.id);
              showTimedModalNotice(
                context: context,
                duration: const Duration(seconds: 3),
                icon: Icons.check_circle_outline,
                iconColor: Theme.of(context).colorScheme.tertiary,
                text: "Student deleted successfully",
                onComplete: (_) {
                  Navigator.of(context).pop();
                },
              );
            },
          );
        },
      ),
    );
  }
}
