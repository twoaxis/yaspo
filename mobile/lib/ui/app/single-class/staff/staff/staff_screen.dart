import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/util/plan_util.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff/staff_header.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff/staff_widget.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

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
      var data = await GetIt.I<StaffService>().getStaff();
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_staff',
        parameters: {'status': 'success'},
      );
      if (mounted) {
        setState(() {
          staffs = data;
        });
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_staff',
        parameters: {'status': 'failed'},
      );
      if (mounted) setState(() => error = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _addStaff(Staff staff) {
    setState(() {
      staffs.insert(0, staff);
    });
  }

  void _updateStaff(Staff updatedStaff) {
    var staffIndex = staffs.indexWhere((s) => s.id == updatedStaff.id);
    if (staffIndex != -1) {
      setState(() {
        staffs[staffIndex] = updatedStaff;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var user = context.watch<UserCubit>().state;
    var limitReached = PlanUtil.hasReachedStaffLimit(user?.tenant?.plan, staffs.length);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              StaffHeader(addStaff: _addStaff, limitReached: limitReached),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: fetchStaff,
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
    if (loading && staffs.isEmpty) {
      return ListView.separated(
        itemCount: 10,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) => const MemberSkeleton(),
      );
    }

    if ((error || staffs.isEmpty) && !loading) {
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Text(
                error
                    ? 'Failed to load staff. Please try again.'
                    : 'No staff available.',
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
        itemCount: staffs.length,
        separatorBuilder: (context, index) =>
            Divider(color: Theme.of(context).colorScheme.outline, height: 2),
        itemBuilder: (context, index) {
          var staff = staffs[index];
          return StaffWidget(
            staff: staff,
            onDelete: () {
              setState(() {
                staffs.removeWhere((s) => s.id == staff.id);
              });
              showTimedModalNotice(
                context: context,
                duration: const Duration(seconds: 3),
                icon: Icons.check_circle_outline,
                iconColor: Theme.of(context).colorScheme.tertiary,
                text: "Staff deleted successfully",
                onComplete: (_) {
                  Navigator.pop(context);
                },
              );
            },
            onUpdate: _updateStaff,
          );
        },
      ),
    );
  }
}
