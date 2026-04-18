import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff_app_host.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class StaffClassesScreen extends StatefulWidget {
  const StaffClassesScreen({super.key});

  @override
  State<StaffClassesScreen> createState() => _StaffClassesScreenState();
}

class _StaffClassesScreenState extends State<StaffClassesScreen> {
  bool loading = true;
  bool error = false;
  List<ClassModel> classes = [];
  bool _canManageClasses = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userCubit = context.read<UserCubit>();
      if (userCubit.state != null) {
        setState(() {
          _canManageClasses = userCubit.state!.permissions.contains(Permission.MANAGE_STAFF); // Using MANAGE_STAFF as proxy for admin if MANAGE_CLASSES missing
        });
      }
      fetchClasses();
    });
  }

  Future<void> fetchClasses() async {
    setState(() {
      loading = true;
      error = false;
    });

    try {
      final classService = GetIt.I<ClassService>();
      List<ClassModel> data;
      if (_canManageClasses) {
        data = await classService.getClasses();
      } else {
        data = await classService.getMyClasses();
      }

      if (mounted) {
        setState(() {
          classes = data;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error = true;
          loading = false;
        });
      }
    }
  }

  Future<void> deleteClass(ClassModel cls) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete class'),
        content: Text('Are you sure you want to delete ${cls.name}? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    try {
      await GetIt.I<ClassService>().deleteClass(cls.id);
      await fetchClasses();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to delete class')),
        );
      }
    }
  }

  void openAddClassModal() {
    showDialog(
      context: context,
      builder: (context) {
        final TextEditingController controller = TextEditingController();
        bool isSubmitting = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: const Text('Add a New Class'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ThemedInputField(
                    controller: controller,
                    labelText: 'Class Name',
                    hintText: 'e.g. Math 2025',
                    textInputAction: TextInputAction.done,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isSubmitting ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: isSubmitting ? null : () async {
                    if (controller.text.trim().isEmpty) return;
                    setModalState(() => isSubmitting = true);
                    try {
                      await GetIt.I<ClassService>().createClass(controller.text.trim());
                      if (context.mounted) Navigator.pop(context);
                      await fetchClasses();
                    } catch (_) {
                      setModalState(() => isSubmitting = false);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Failed to create class')),
                        );
                      }
                    }
                  },
                  child: isSubmitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator()) : const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Classes',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                if (_canManageClasses)
                  IconButton(
                    onPressed: openAddClassModal,
                    icon: const Icon(Icons.add),
                    color: Theme.of(context).colorScheme.primary,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : error
                      ? Center(
                          child: Text(
                            'Failed to load classes.',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: fetchClasses,
                          child: classes.isEmpty
                              ? ListView(
                                  children: [
                                    Center(
                                      child: Padding(
                                        padding: const EdgeInsets.only(top: 50.0),
                                        child: Text(
                                          'No classes available.',
                                          style: TextStyle(
                                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  itemCount: classes.length,
                                  itemBuilder: (context, index) {
                                    final cls = classes[index];
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      child: ListTile(
                                        title: Text(cls.name),
                                        trailing: _canManageClasses
                                            ? IconButton(
                                                icon: const Icon(Icons.delete_outline),
                                                color: Theme.of(context).colorScheme.error,
                                                onPressed: () => deleteClass(cls),
                                              )
                                            : const Icon(Icons.chevron_right),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => StaffAppHost(classId: cls.id, className: cls.name),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
