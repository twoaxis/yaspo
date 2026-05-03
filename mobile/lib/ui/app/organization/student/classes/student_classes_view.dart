import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/user_service.dart';
import 'package:yaspo_mobile/cubit/class/class_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/cubit/class/assigned_class_cubit.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/organization/student/classes/student_class_widget.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class StudentClassesView extends StatefulWidget {
  const StudentClassesView({super.key});

  @override
  State<StudentClassesView> createState() => _StudentClassesViewState();
}

class _StudentClassesViewState extends State<StudentClassesView> {
  bool loading = true;
  bool error = false;

  @override
  void initState() {
    super.initState();
    fetchClasses();
  }

  Future<void> fetchClasses() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = false;
    });

    try {
      var user = context.read<UserCubit>().state;
      if (user == null) throw Exception("User session not found");

      var data = await GetIt.I<UserService>().getMyClasses();

      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_student_classes',
        parameters: {'status': 'success', 'count': data.length},
      );

      if (mounted) {
        context.read<ClassCubit>().setClasses(data);
        setState(() {
          loading = false;
        });
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_student_classes',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        setState(() {
          error = true;
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var user = context.watch<UserCubit>().state;
    return MultiBlocListener(
      listeners: [
        BlocListener<AssignedClassCubit, Set<String>>(
          listener: (context, assignedIds) {
            if (mounted) fetchClasses();
          },
        ),
        BlocListener<UserCubit, User?>(
          listener: (context, user) {
            if (mounted) fetchClasses();
          },
        ),
      ],
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      user?.tenant?.name ?? 'Classes',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: RefreshIndicator(
                onRefresh: fetchClasses,
                color: Theme.of(context).colorScheme.primary,
                backgroundColor: Theme.of(context).colorScheme.surface,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
                  child: _buildContent(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (loading && context.read<ClassCubit>().state.isEmpty) {
      return ListView.separated(
        itemCount: 10,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) => const StudentClassSkeleton(),
      );
    }

    if (error && context.read<ClassCubit>().state.isEmpty) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Text(
                  'Failed to load classes.\nPlease try again later.',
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

    return BlocBuilder<ClassCubit, List<ClassModel>>(
      builder: (context, classes) {
        if (classes.isEmpty) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Text(
                      'No classes available.',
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
          itemCount: classes.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            var cls = classes[index];
            return StudentClassWidget(cls: cls);
          },
        );
      },
    );
  }
}
