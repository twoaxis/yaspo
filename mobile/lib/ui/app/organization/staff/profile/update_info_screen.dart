import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/profile/widgets/profile_class_section.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/profile/widgets/staff_permissions_section.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/profile/widgets/update_info_form.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/profile/widgets/update_info_header.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class UpdateInfoScreen extends StatefulWidget {
  final Student? student;
  final Staff? staff;
  final String classId;

  const UpdateInfoScreen({
    super.key,
    this.student,
    this.staff,
    this.classId = 'single',
  }) : assert(student != null || staff != null);

  @override
  State<UpdateInfoScreen> createState() => _UpdateInfoScreenState();
}

class _UpdateInfoScreenState extends State<UpdateInfoScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late Set<Permission> selectedPermissions;
  final Set<String> selectedClassIds = {};
  late final bool _isOrganization;
  List<ClassModel> availableClasses = [];
  bool loadingClasses = false;
  Set<String> initialClassIds = {};

  late final bool isStudent;

  bool isSubmitting = false;
  bool emailSubmitted = false;
  bool nameSubmitted = false;

  bool get isFormValid {
    if (nameController.text.trim().isEmpty) return false;
    if (emailController.text.trim().isEmpty) return false;
    if (!isStudent && selectedPermissions.isEmpty) return false;
    return true;
  }

  bool get hasDataChanged {
    bool basicInfoChanged;
    if (isStudent) {
      basicInfoChanged =
          nameController.text.trim() != widget.student!.name ||
          emailController.text.trim() != widget.student!.email;
    } else {
      var staff = widget.staff!;
      basicInfoChanged =
          nameController.text.trim() != staff.name ||
          emailController.text.trim() != staff.email ||
          !setEquals(selectedPermissions, staff.permissions.toSet());
    }

    return basicInfoChanged || !setEquals(selectedClassIds, initialClassIds);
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
    }

    _isOrganization =
        context.read<UserCubit>().state?.tenant?.type ==
        TenantType.ORGANIZATION;

    if (_isOrganization) {
      _fetchClassesInfo();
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

  Future<void> _fetchClassesInfo() async {
    setState(() => loadingClasses = true);
    try {
      var classService = GetIt.I<ClassService>();
      availableClasses = await classService.getClasses();

      List<ClassModel> assignedClasses = [];
      if (isStudent) {
        assignedClasses = await GetIt.I<StudentService>().getStudentClasses(
          widget.student!.id,
        );
      } else {
        assignedClasses = await GetIt.I<StaffService>().getStaffClasses(
          widget.staff!.id,
        );
      }

      if (mounted) {
        setState(() {
          selectedClassIds.clear();
          selectedClassIds.addAll(assignedClasses.map((c) => c.id));
          initialClassIds = Set.from(selectedClassIds);
          loadingClasses = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loadingClasses = false);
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

        if (_isOrganization && !setEquals(selectedClassIds, initialClassIds)) {
          await GetIt.I<StudentService>().assignClassesToStudent(
            widget.student!.id,
            selectedClassIds.toList(),
          );
        }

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
        );
        await GetIt.I<AnalyticsService>().trackEvent(
          'update_staff_info',
          parameters: {
            'status': 'success',
            'is_educator': selectedPermissions
                .contains(Permission.EDUCATOR)
                .toString(),
            'class_count': selectedClassIds.length,
          },
        );
        result = Staff(
          id: staff.id,
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          permissions: selectedPermissions.toList(),
          createdAt: staff.createdAt,
        );

        if (mounted && staff.id == context.read<UserCubit>().state?.id) {
          context.read<UserCubit>().setUserModel(
            User(
              tenant: context.read<UserCubit>().state?.tenant,
              name: nameController.text.trim(),
              email: emailController.text.trim(),
              type: UserType.STAFF,
              id: staff.id,
              permissions: selectedPermissions.toList(),
            ),
          );
        }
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
    String headerName = isStudent ? widget.student!.name : widget.staff!.name;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              UpdateInfoHeader(name: headerName),
              const SizedBox(height: 30),
              Expanded(
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UpdateInfoForm(
                          nameController: nameController,
                          emailController: emailController,
                          nameSubmitted: nameSubmitted,
                          emailSubmitted: emailSubmitted,
                        ),
                        if (!isStudent)
                          StaffPermissionsSection(
                            selectedPermissions: selectedPermissions,
                            onPermissionChanged: (permission, isSelected) {
                              setState(() {
                                if (isSelected) {
                                  selectedPermissions.add(permission);
                                } else {
                                  selectedPermissions.remove(permission);
                                  if (permission == Permission.EDUCATOR) {
                                    selectedClassIds.clear();
                                  }
                                }
                              });
                            },
                          ),
                        if (_isOrganization &&
                            (isStudent ||
                                selectedPermissions.contains(
                                  Permission.EDUCATOR,
                                )))
                          ProfileClassSection(
                            loadingClasses: loadingClasses,
                            availableClasses: availableClasses,
                            selectedClassIds: selectedClassIds,
                            onClassChanged: (id, isSelected) {
                              setState(() {
                                if (isSelected) {
                                  selectedClassIds.add(id);
                                } else {
                                  selectedClassIds.remove(id);
                                }
                              });
                            },
                          ),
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
