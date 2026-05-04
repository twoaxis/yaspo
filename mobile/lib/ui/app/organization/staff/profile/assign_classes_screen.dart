import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/class/assigned_class_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AssignClassesScreen extends StatefulWidget {
  final List<ClassModel> allClasses;
  final List<String> initialSelectedIds;
  final String targetId;
  final bool isStudent;

  const AssignClassesScreen({
    super.key,
    required this.allClasses,
    required this.initialSelectedIds,
    required this.targetId,
    required this.isStudent,
  });

  @override
  State<AssignClassesScreen> createState() => _AssignClassesScreenState();
}

class _AssignClassesScreenState extends State<AssignClassesScreen> {
  late Set<String> _selectedIds;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedIds = Set.from(widget.initialSelectedIds);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    setState(() => _isSubmitting = true);
    try {
      if (widget.isStudent) {
        await GetIt.I<StudentService>().assignClassesToStudent(
          widget.targetId,
          _selectedIds.toList(),
        );
      } else {
        await GetIt.I<StaffService>().assignClasses(
          widget.targetId,
          _selectedIds.toList(),
        );
      }

      if (!mounted) return;
      if (widget.targetId == context.read<UserCubit>().state?.id) {
        context.read<AssignedClassCubit>().setAssignedClasses(_selectedIds);
      }

      await GetIt.I<AnalyticsService>().trackEvent(
        'assign_classes',
        parameters: {
          'status': 'success',
          'target_id': widget.targetId,
          'is_student': widget.isStudent.toString(),
          'class_count': _selectedIds.length,
        },
      );

      if (!mounted) return;

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "Classes assigned successfully",
        onComplete: (_) {
          if (mounted) Navigator.pop(context, true);
        },
      );
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'assign_classes',
        parameters: {
          'status': 'failed',
          'target_id': widget.targetId,
          'error': e.toString(),
        },
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "An error has occurred",
          onComplete: (_) {},
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    var filteredClasses = widget.allClasses
        .where(
          (cls) => cls.name.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      size: 24,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    'Assign Classes',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search classes...",
                    prefixIcon: Icon(
                      Icons.search,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    hintStyle: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Classes',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filteredClasses.isEmpty
                    ? Center(
                        child: Text(
                          'No classes found',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: filteredClasses.length,
                        itemBuilder: (context, index) {
                          var cls = filteredClasses[index];
                          var isSelected = _selectedIds.contains(cls.id);
                          return CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            activeColor: Theme.of(
                              context,
                            ).colorScheme.primary.withAlpha(204),
                            checkColor: Theme.of(context).colorScheme.surface,
                            title: Text(
                              cls.name,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 16,
                              ),
                            ),
                            value: isSelected,
                            onChanged: (v) {
                              setState(() {
                                if (v!) {
                                  _selectedIds.add(cls.id);
                                } else {
                                  _selectedIds.remove(cls.id);
                                }
                              });
                            },
                          );
                        },
                      ),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                text: _isSubmitting ? "Saving..." : "Apply Changes",
                onPressed: _isSubmitting ? null : _saveChanges,
                enabled: !_isSubmitting,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
