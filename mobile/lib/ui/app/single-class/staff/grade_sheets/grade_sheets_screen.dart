import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_cubit.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/grade_sheets_header.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/student_grade/grade_sheets_records_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/grade_sheets/sheet_item_widget.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class GradeSheets extends StatefulWidget {
  const GradeSheets({super.key, this.classId = 'single'});
  final String classId;

  @override
  State<GradeSheets> createState() => _GradeSheetsState();
}

class _GradeSheetsState extends State<GradeSheets> {
  bool loading = false;
  bool error = false;

  @override
  void initState() {
    super.initState();
    fetchGradeSheets();
  }

  Future<void> fetchGradeSheets() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = false;
    });

    try {
      var sheets = await GetIt.I<GradeSheetService>().getGradeSheets(
        widget.classId,
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_grade_sheets',
        parameters: {'type': 'staff', 'status': 'success'},
      );
      if (mounted) {
        context.read<GradeSheetCubit>().setGradeSheets(sheets);
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_grade_sheets',
        parameters: {'type': 'staff', 'status': 'failed'},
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
              GradeSheetsHeader(classId: widget.classId),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: fetchGradeSheets,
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
    var gradeSheets = context.watch<GradeSheetCubit>().state;
    if (loading && gradeSheets.isEmpty) {
      return ListView.separated(
        itemCount: 10,
        separatorBuilder: (_, _) => const SizedBox(height: 20),
        itemBuilder: (context, index) => const SheetItemSkeleton(),
      );
    }

    if ((error || gradeSheets.isEmpty) && !loading) {
      return LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Text(
                error
                    ? 'Failed to load grade sheets. Please try again.'
                    : 'No grade sheets available.',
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

    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 16),
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: gradeSheets.length,
      separatorBuilder: (_, _) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        var sheet = gradeSheets[index];
        return SheetItemWidget(
          text: sheet.name,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GradeSheetRecordScreen(
                  gradeSheet: sheet,
                  classId: widget.classId,
                  onUpdatedVisibility: (newVisibility) {
                    context.read<GradeSheetCubit>().updateGradeSheetVisibility(
                      sheet.id,
                      newVisibility,
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
