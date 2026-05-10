import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/model/quiz/submission.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/submissions/submission_details_screen.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class QuizSubmissionsScreen extends StatefulWidget {
  const QuizSubmissionsScreen({
    super.key,
    required this.quizId,
    this.classId = 'single',
  });

  final String quizId;
  final String classId;

  @override
  State<QuizSubmissionsScreen> createState() => _QuizSubmissionsScreenState();
}

class _QuizSubmissionsScreenState extends State<QuizSubmissionsScreen> {
  List<Submission> submissions = [];
  bool loading = true;
  bool error = false;

  late final bool isStudent;

  @override
  void initState() {
    super.initState();
    _fetchSubmissions();
  }

  Future<void> _exportToGradeSheet() async {
    TextEditingController controller = TextEditingController();

    var confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export to Grade Sheet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter a name for the new grade sheet:'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Grade Sheet Name',
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Export'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    var name = controller.text.trim();
    if (name.isEmpty) return;

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      var newSheet = await GetIt.I<GradeSheetService>().addGradeSheet(
        name,
        false,
        widget.classId,
      );

      var records = submissions.map((sub) => {
        'student_id': sub.studentId,
        'grade': sub.totalScore,
      }).toList();

      if (records.isNotEmpty) {
        await GetIt.I<GradeSheetService>().bulkImportRecords(
          newSheet.id,
          records,
          widget.classId,
        );
      }

      if (!mounted) return;
      Navigator.pop(context); // close progress dialog

      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.primary,
        text: 'Successfully exported to grade sheet',
        onComplete: (_) {},
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // close progress dialog
      showTimedModalNotice(
        context: context,
        duration: const Duration(seconds: 3),
        icon: Icons.error_outline,
        iconColor: Theme.of(context).colorScheme.error,
        text: 'Failed to export',
        onComplete: (_) {},
      );
    }
  }

  Future<void> _fetchSubmissions() async {
    setState(() {
      loading = true;
      error = false;
    });

    try {
      var data = await GetIt.I<QuizService>().getSubmissions(
        widget.quizId,
        widget.classId,
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_submissions',
        parameters: {'status': 'success'},
      );
      if (mounted) {
        setState(() {
          submissions = data;
        });
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'fetch_submissions',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        setState(() => error = true);
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    var dateFormat = DateFormat('MMM dd, yyyy HH:mm');
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back,
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Submissions',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _exportToGradeSheet,
                      icon: const Icon(Icons.file_upload_outlined),
                      tooltip: 'Export to Grade Sheet',
                    )
                  ],
                ),
              ),
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : error
                    ? Center(
                        child: Text(
                          'Failed to load submissions',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      )
                    : submissions.isEmpty
                    ? Center(
                        child: Text(
                          'No submissions yet',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: submissions.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          var sub = submissions[index];
                          return Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ListTile(
                              title: Text(sub.studentName),
                              subtitle: Text(
                                'Submitted: ${dateFormat.format(sub.submittedAt)}',
                              ),
                              trailing: Text(
                                'Score: ${sub.totalScore}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SubmissionDetailsScreen(
                                      quizId: widget.quizId,
                                      submissionId: sub.id,
                                      classId: widget.classId,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
