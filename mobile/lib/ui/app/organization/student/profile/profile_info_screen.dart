import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/user_service.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/app/organization/student/profile/profile_info_header.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class ProfileInfoScreen extends StatefulWidget {
  final Student student;

  const ProfileInfoScreen({super.key, required this.student});

  @override
  State<ProfileInfoScreen> createState() => _ProfileInfoScreenState();
}

class _ProfileInfoScreenState extends State<ProfileInfoScreen> {
  List<ClassModel> _assignedClasses = [];
  bool loadingClasses = true;

  @override
  void initState() {
    super.initState();
    _fetchAssignedClasses();
  }

  Future<void> _fetchAssignedClasses() async {
    setState(() => loadingClasses = true);
    try {
      var classes = await GetIt.I<UserService>().getMyClasses();
      if (mounted) {
        setState(() {
          _assignedClasses = classes;
          loadingClasses = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loadingClasses = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
            child: loadingClasses
                ? ProfileInfoSkeleton()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ProfileInfoHeader(
                        name: widget.student.name,
                        email: widget.student.email,
                        createdAt: widget.student.createdAt,
                      ),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Classes (${_assignedClasses.length})",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (loadingClasses)
                        const ClassChipsSkeleton()
                      else if (_assignedClasses.isEmpty)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "No classes assigned.",
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                        )
                      else
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 8.0,
                            runSpacing: 4.0,
                            children: _assignedClasses.map((c) {
                              return Chip(
                                label: Text(
                                  c.name,
                                  style: TextStyle(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.outlineVariant,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                side: BorderSide.none,
                              );
                            }).toList(),
                          ),
                        ),
                      const SizedBox(height: 24),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
