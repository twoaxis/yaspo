import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/staff_service.dart';
import 'package:yaspo_staff/model/staff/staff.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/staff/screens/add_staff_screen.dart';
import 'package:yaspo_staff/ui/app/staff/widget/staff_body.dart';
import 'package:yaspo_staff/ui/common/message/empty_message.dart';
import 'package:yaspo_staff/ui/common/message/error_message.dart';
import 'package:yaspo_staff/values/spaces.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  List<Staff> staffs = [];
  bool loading = false;
  bool error = false;

  @override
  void initState() {
    super.initState();
    fetchStaff();
  }

  Future<void> fetchStaff() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = false;
    });

    try {
      final data = await GetIt.I<StaffService>().getStaff();
      if (mounted) {
        setState(() {
          staffs = data;
        });
      }
    } catch (_) {
      if (mounted) setState(() => error = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 27),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.arrow_back,
                    color: colorScheme.onPrimary,
                    size: 25,
                  ),
                ),
                Text(
                  'Staff',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    Icons.add,
                    size: 32,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  onPressed: () async {
                    final newStaff = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddStaffScreen(),
                      ),
                    );
                    if (newStaff != null && mounted) {
                      setState(() {
                        staffs.insert(0, newStaff);
                      });
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: RefreshIndicator(
                onRefresh: fetchStaff,
                color: colorScheme.primary,
                backgroundColor: colorScheme.surface,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      loading
                          ? SizedBox(
                        height: MediaQuery.of(context).size.height * 0.6,
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                          : error
                          ? SizedBox(
                        height: MediaQuery.of(context).size.height * 0.6,
                        child: const Center(
                          child: ErrorMessage(
                            text:
                            'Failed to load staffs. Please try again.',
                          ),
                        ),
                      )
                          : staffs.isEmpty
                          ? SizedBox(
                        height: MediaQuery.of(context).size.height * 0.6,
                        child: const Center(
                          child: EmptyMessage(
                            text: 'No staff available.',
                          ),
                        ),
                      )
                          : Column(
                        children: List.generate(staffs.length, (
                            index,
                            ) {
                          final staff = staffs[index];
                          return Padding(
                            key: ValueKey(staff.id),
                            padding: EdgeInsets.only(
                              bottom: 21,
                              top: index == 0 ? 8 : 0,
                            ),
                            child: StaffBody(
                              staff: staff,
                              onDelete: (){
                                setState(() {
                                  staffs.removeWhere(
                                        (a) => a.id == staff.id,
                                  );
                                });
                              },
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
