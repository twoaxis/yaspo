import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_cubit.dart';
import 'package:yaspo_mobile/ui/common/skeleton/skeletons.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class StudentGradeSheetsScreen extends StatefulWidget {
  const StudentGradeSheetsScreen({super.key, this.classId = 'single'});
  final String classId;

  @override
  State<StudentGradeSheetsScreen> createState() =>
      _StudentGradeSheetsScreenState();
}

class _StudentGradeSheetsScreenState extends State<StudentGradeSheetsScreen> {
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
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_grade_sheets',
        parameters: {'type': 'student', 'status': 'success'},
      );
      var sheets = await GetIt.I<GradeSheetService>().getGradeSheets(widget.classId);
      if (mounted) {
        context.read<GradeSheetCubit>().setGradeSheets(sheets);
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_grade_sheets',
        parameters: {'type': 'student', 'status': 'failed'},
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
              _buildHeader(context),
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

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).colorScheme.onSurface,
            size: 25,
          ),
        ),
        Text(
          'My Grades',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    var gradeSheets = context.watch<GradeSheetCubit>().state;

    if (loading && gradeSheets.isEmpty) {
      return  ListView.separated(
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
                    : 'No grades available.',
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
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline,
              width: 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    sheet.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                Text(
                  sheet.grade ?? "No Grade",
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: sheet.grade != null
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
