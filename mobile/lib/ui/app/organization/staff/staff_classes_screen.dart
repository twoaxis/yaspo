import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/abstract/user_service.dart';
import 'package:yaspo_mobile/cubit/class/assigned_class_cubit.dart';
import 'package:yaspo_mobile/cubit/class/class_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/widgets/staff_class_widget.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/widgets/staff_classes_header.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class StaffClassesScreen extends StatelessWidget {
  const StaffClassesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ClassCubit(),
      child: const _StaffClassesView(),
    );
  }
}

class _StaffClassesView extends StatefulWidget {
  const _StaffClassesView();

  @override
  State<_StaffClassesView> createState() => _StaffClassesViewState();
}

class _StaffClassesViewState extends State<_StaffClassesView> {
  bool loading = true;
  bool error = false;
  bool _isFetching = false;

  @override
  void initState() {
    super.initState();
    fetchClasses();
  }

  Future<void> fetchClasses() async {
    if (!mounted || _isFetching) return;
    
    _isFetching = true;
    setState(() {
      loading = true;
      error = false;
    });

    try {
      var classService = GetIt.I<ClassService>();
      var staffService = GetIt.I<StaffService>();
      var userCubit = context.read<UserCubit>();
      var assignedCubit = context.read<AssignedClassCubit>();
      var user = userCubit.state;

      if (user == null) {
        if (mounted) {
          setState(() {
            error = true;
            loading = false;
          });
        }
        return;
      }

      try {
        await userCubit.refreshSession();
        user = userCubit.state;
      } catch (_) {}

      var userId = user!.id;
      var permissions = user.permissions;

      List<ClassModel> assignedClasses = [];
      try {
        assignedClasses = await staffService.getStaffClasses(userId);
      } catch (_) {
        try {
          assignedClasses = await GetIt.I<UserService>().getMyClasses();
        } catch (_) {
          assignedClasses = [];
        }
      }

      if (mounted) {
        assignedCubit.setAssignedClasses(assignedClasses.map((c) => c.id));
      }

      List<ClassModel> data = [];
      bool isManager = permissions.contains(Permission.MANAGE_CLASSES);
      bool isEducator = permissions.contains(Permission.EDUCATOR);

      if (isManager) {
        data = await classService.getClasses();
      } else if (isEducator) {
        data = assignedClasses;
      } else {
        data = [];
      }

      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_classes',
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
        'fetch_classes',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        setState(() {
          error = true;
          loading = false;
        });
      }
    } finally {
      _isFetching = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AssignedClassCubit, Set<String>>(
          listenWhen: (previous, current) => !setEquals(previous, current),
          listener: (context, assignedIds) {
            if (mounted) fetchClasses();
          },
        ),
        BlocListener<UserCubit, User?>(
          listenWhen: (previous, current) =>
              !listEquals(previous?.permissions, current?.permissions),
          listener: (context, user) {
            if (mounted) fetchClasses();
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: fullscreenSpacing,
                ),
                child: StaffClassesHeader(onClassCreated: fetchClasses),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: fetchClasses,
                  color: Theme.of(context).colorScheme.primary,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: fullscreenSpacing,
                    ),
                    child: _buildContent(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (loading && context.read<ClassCubit>().state.isEmpty) {
      return const Center(child: CircularProgressIndicator());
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

    return BlocBuilder<AssignedClassCubit, Set<String>>(
      builder: (context, assignedIds) {
        return BlocBuilder<ClassCubit, List<ClassModel>>(
          builder: (context, classes) {
            if (classes.isEmpty) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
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
                return StaffClassWidget(
                  cls: cls,
                  isAssigned: assignedIds.contains(cls.id),
                  onDeleted: () {
                    context.read<ClassCubit>().deleteClass(cls.id);
                  },
                  onUpdated: (updatedCls) {
                    context.read<ClassCubit>().updateClass(updatedCls);
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
