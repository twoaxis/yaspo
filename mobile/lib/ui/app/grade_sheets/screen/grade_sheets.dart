import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/cubit/grade_sheet/grade_sheet_cubit.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/grade_sheets/screen/add_grade_sheet.dart';
import 'package:yaspo_mobile/ui/app/grade_sheets/screen/grade_sheets_records.dart';
import 'package:yaspo_mobile/ui/app/grade_sheets/widget/sheet_item.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class GradeSheets extends StatefulWidget {
  const GradeSheets({super.key});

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
      var sheets = await GetIt.I<GradeSheetService>().getGradeSheets();
      if (mounted) {
        context.read<GradeSheetCubit>().setGradeSheets(sheets);
      }
    } catch (e) {
      if (mounted) setState(() => error = true);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    var gradeSheets = context.watch<GradeSheetCubit>().state;
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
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
                  'Grade Sheets',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.add, size: 32, color: colorScheme.onPrimary),
                  onPressed: () async {
                    var newSheet = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddGradeSheetScreen(),
                      ),
                    );

                    if (newSheet != null && context.mounted) {
                      context.read<GradeSheetCubit>().setGradeSheets([
                        newSheet,
                        ...gradeSheets,
                      ]);
                    }
                  },
                ),
              ],
            ),

            const SizedBox(height: 16),

            Expanded(
              child: RefreshIndicator(
                onRefresh: fetchGradeSheets,
                color: colorScheme.primary,
                backgroundColor: colorScheme.surface,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      if (loading)
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (error)
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Center(
                            child: Text(
                              "Failed to load grade sheets. Please try again.",
                              style: TextStyle(
                                color: colorScheme.onPrimary.withValues(
                                  alpha: 0.5,
                                ),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else if (gradeSheets.isEmpty)
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Center(
                            child: Text(
                              "No grade sheets available.",
                              style: TextStyle(
                                color: colorScheme.onPrimary.withValues(
                                  alpha: 0.5,
                                ),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else
                        Column(
                          children: List.generate(gradeSheets.length, (index) {
                            var sheet = gradeSheets[index];
                            return SheetItem(
                              text: sheet.name,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => GradeSheetRecordScreen(
                                      onUpdatedVisibility: (newVisibility) {
                                        context
                                            .read<GradeSheetCubit>()
                                            .updateGradeSheetVisibility(
                                              sheet.id,
                                              newVisibility,
                                            );
                                      },
                                      gradeSheet: sheet,
                                    ),
                                  ),
                                );
                              },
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
