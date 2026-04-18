import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class UpdateInfoScreen extends StatefulWidget {
  final Student? student;
  final Staff? staff;

  const UpdateInfoScreen({super.key, this.student, this.staff})
    : assert(student != null || staff != null);

  @override
  State<UpdateInfoScreen> createState() => _UpdateInfoScreenState();
}

class _UpdateInfoScreenState extends State<UpdateInfoScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late Set<Permission> selectedPermissions;
  final Set<String> selectedClassIds = {};
  List<ClassModel> availableClasses = [];

  late final bool isStudent;

  bool isSubmitting = false;
  bool emailSubmitted = false;
  bool nameSubmitted = false;
  bool loadingClasses = true;

  bool get isFormValid {
    if (nameController.text.trim().isEmpty) return false;
    if (emailController.text.trim().isEmpty) return false;
    if (!isStudent && selectedPermissions.isEmpty) return false;
    if (!isStudent &&
        selectedPermissions.contains(Permission.EDUCATOR) &&
        selectedClassIds.isEmpty) {
      return false;
    }
    return true;
  }

  bool get hasDataChanged {
    if (isStudent) {
      return nameController.text.trim() != widget.student!.name ||
          emailController.text.trim() != widget.student!.email;
    } else {
      var staff = widget.staff!;
      return nameController.text.trim() != staff.name ||
          emailController.text.trim() != staff.email ||
          !setEquals(selectedPermissions, staff.permissions.toSet()) ||
          !setEquals(selectedClassIds, staff.assignedClassIds.toSet());
    }
  }

  @override
  void initState() {
    super.initState();

    isStudent = widget.student != null;

    nameController = TextEditingController(
      text: isStudent ? widget.student!.name : widget.staff!.name,
    );
    emailController = TextEditingController(
      text: isStudent ? widget.student!.email : widget.staff!.email,
    );

    if (!isStudent) {
      selectedPermissions = widget.staff!.permissions.toSet();
      selectedClassIds.addAll(widget.staff!.assignedClassIds);
      fetchClasses();
    }

    nameController.addListener(() => setState(() {}));
    emailController.addListener(() {
      if (emailSubmitted) {
        emailSubmitted = false;
        formKey.currentState?.validate();
      }
      setState(() {});
    });
  }

  Future<void> fetchClasses() async {
    try {
      var classes = await GetIt.I<ClassService>().getClasses();
      if (mounted) {
        setState(() {
          availableClasses = classes;
          loadingClasses = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => loadingClasses = false);
      }
    }
  }

  Future<void> updateInfo() async {
    setState(() {
      emailSubmitted = true;
      nameSubmitted = true;
    });

    if (!formKey.currentState!.validate()) return;

    if (!isStudent && selectedPermissions.isEmpty) {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "Staff must have at least one permission",
        onComplete: (_) {},
      );
      return;
    }

    if (!isStudent &&
        selectedPermissions.contains(Permission.EDUCATOR) &&
        selectedClassIds.isEmpty) {
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "Educator must be assigned to at least one class",
        onComplete: (_) {},
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      dynamic result;
      if (isStudent) {
        await GetIt.I<StudentService>().updateStudentInfo(
          widget.student!.id,
          nameController.text.trim(),
          emailController.text.trim(),
        );
        await GetIt.I<AnalyticsService>().trackEvent(
          'update_student_info',
          parameters: {'status': 'success'},
        );

        if (!mounted) return;

        var updatedStudent = Student(
          id: widget.student!.id,
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          createdAt: widget.student!.createdAt,
        );

        context.read<StudentCubit>().updateStudent(updatedStudent);
        result = updatedStudent;
      } else {
        var staff = widget.staff!;
        await GetIt.I<StaffService>().updateStaff(
          staff.id,
          name: nameController.text.trim() != staff.name
              ? nameController.text.trim()
              : null,
          email: emailController.text.trim() != staff.email
              ? emailController.text.trim()
              : null,
          permissions:
              !setEquals(selectedPermissions, staff.permissions.toSet())
              ? selectedPermissions.toList()
              : null,
          assignedClassIds:
              !setEquals(selectedClassIds, staff.assignedClassIds.toSet())
              ? selectedClassIds.toList()
              : null,
        );
        await GetIt.I<AnalyticsService>().trackEvent(
          'update_staff_info',
          parameters: {
            'status': 'success',
            'is_educator': selectedPermissions.contains(Permission.EDUCATOR).toString(),
            'class_count': selectedClassIds.length,
          },
        );
        result = Staff(
          id: staff.id,
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          permissions: selectedPermissions.toList(),
          createdAt: staff.createdAt,
          assignedClassIds: selectedClassIds.toList(),
        );
      }

      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "${isStudent ? "Student" : "Staff"} updated successfully",
        onComplete: (_) => Navigator.pop(context, result),
      );
    } on EmailAlreadyExist {
      await GetIt.I<AnalyticsService>().trackEvent(
        'update_info',
        parameters: {
          'type': isStudent ? 'student' : 'staff',
          'status': 'failed',
          'error': 'already_exists',
        },
      );
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "E-mail is already used",
        onComplete: (_) {},
      );
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'update_info',
        parameters: {
          'type': isStudent ? 'student' : 'staff',
          'status': 'failed',
          'error': 'unknown_error',
        },
      );
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline_outlined,
        iconColor: Theme.of(context).colorScheme.primary,
        text: "An error has occurred",
        onComplete: (_) {},
      );
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.arrow_back,
                      size: 25,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isStudent ? widget.student!.name : widget.staff!.name,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Expanded(
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ThemedInputField(
                          controller: nameController,
                          labelText: "Name",
                          hintText: "Ahmed Helmy",
                          textInputAction: TextInputAction.next,
                          validator: (input) =>
                              validateName(input, isSubmitted: nameSubmitted),
                        ),
                        const SizedBox(height: 31),
                        ThemedInputField(
                          controller: emailController,
                          labelText: "Email",
                          hintText: "ahmedhelmy@twoaxis.org",
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          validator: (input) =>
                              validateEmail(input, isSubmitted: emailSubmitted),
                        ),
                        if (!isStudent) ...[
                          const SizedBox(height: 20),
                          Divider(
                            color: Theme.of(context).colorScheme.outline,
                            height: 3,
                            thickness: 2.5,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Staff Permissions',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          ...Permission.values.map((permission) {
                            return CheckboxListTile(
                              controlAffinity: ListTileControlAffinity.leading,
                              checkColor: Theme.of(context).colorScheme.surface,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                permission.name
                                    .replaceAll('_', ' ')
                                    .toLowerCase()
                                    .split(' ')
                                    .map(
                                      (e) =>
                                          e[0].toUpperCase() + e.substring(1),
                                    )
                                    .join(' '),
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                ),
                              ),
                              value: selectedPermissions.contains(permission),
                              onChanged: (v) {
                                setState(() {
                                  if (v!) {
                                    selectedPermissions.add(permission);
                                  } else {
                                    selectedPermissions.remove(permission);
                                    if (permission == Permission.EDUCATOR) {
                                      selectedClassIds.clear();
                                    }
                                  }
                                });
                              },
                            );
                          }),
                          if (selectedPermissions.contains(Permission.EDUCATOR)) ...[
                            const SizedBox(height: 20),
                            Divider(
                              color: Theme.of(context).colorScheme.outline,
                              height: 3,
                              thickness: 2.5,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Assign Classes',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            if (loadingClasses)
                              const Center(child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ))
                            else if (availableClasses.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16.0),
                                child: Text(
                                  "No classes available to assign.",
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    fontSize: 14,
                                  ),
                                ),
                              )
                            else
                              Column(
                                children: availableClasses.map((cls) {
                                  return CheckboxListTile(
                                    controlAffinity: ListTileControlAffinity.leading,
                                    checkColor: Theme.of(context).colorScheme.surface,
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      cls.name,
                                      style: TextStyle(
                                        color: Theme.of(context).colorScheme.onSurface,
                                      ),
                                    ),
                                    value: selectedClassIds.contains(cls.id),
                                    onChanged: (v) {
                                      setState(() {
                                        if (v!) {
                                          selectedClassIds.add(cls.id);
                                        } else {
                                          selectedClassIds.remove(cls.id);
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              PrimaryButton(
                text: isSubmitting ? "Updating..." : "Update Info",
                onPressed: isFormValid && hasDataChanged && !isSubmitting
                    ? updateInfo
                    : null,
                enabled: isFormValid && hasDataChanged && !isSubmitting,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
