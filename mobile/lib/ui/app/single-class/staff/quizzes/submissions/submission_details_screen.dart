import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/quiz/submission.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class SubmissionDetailsScreen extends StatefulWidget {
  const SubmissionDetailsScreen({
    super.key,
    required this.quizId,
    required this.submissionId,
    this.classId = 'single',
  });

  final String quizId;
  final String submissionId;
  final String classId;

  @override
  State<SubmissionDetailsScreen> createState() =>
      _SubmissionDetailsScreenState();
}

class _SubmissionDetailsScreenState extends State<SubmissionDetailsScreen> {
  SubmissionDetail? submission;
  Quiz? quiz;
  bool loading = true;
  bool error = false;
  bool saving = false;
  Map<String, int> editedGrades = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      loading = true;
      error = false;
    });

    try {
      var quizData = await GetIt.I<QuizService>().getQuiz(
        widget.quizId,
        widget.classId,
      );
      var subData = await GetIt.I<QuizService>().getSubmission(
        widget.quizId,
        widget.submissionId,
        widget.classId,
      );
      await GetIt.I<AnalyticsService>().trackEvent(
        'load_quiz_data',
        parameters: {'status': 'success'},
      );
      if (mounted) {
        setState(() {
          quiz = quizData;
          submission = subData;
        });
      }
    } catch (_) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'load_quiz_data',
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
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: fullscreenSpacing,
                vertical: 12,
              ),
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
                      'Submission Details',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : error || submission == null || quiz == null
                  ? Center(
                      child: Text(
                        'Failed to load details',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    )
                  : _buildContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            submission!.studentName,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Score: ${submission!.totalScore} / ${quiz!.totalPoints}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              if (submission!.needsManualGrading || editedGrades.isNotEmpty)
                ElevatedButton(
                  onPressed: saving ? null : _saveGrades,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                  child: saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save Grades'),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Answers:',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: quiz!.questions?.length ?? 0,
            separatorBuilder: (context, index) => const SizedBox(height: 24),
            itemBuilder: (context, index) {
              var question = quiz!.questions![index];
              var answer = submission!.answers.firstWhere(
                (a) => a.questionId == question.id,
                orElse: () => SubmissionAnswer(
                  questionId: question.id!,
                  selectedAnswerIndex: -1,
                ),
              );

              return _buildQuestionResult(question, answer, index + 1);
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildQuestionResult(
    Question question,
    SubmissionAnswer answer,
    int number,
  ) {
    bool isWritten = question.type == 1;
    bool isCorrect = false;
    bool isUnanswered = false;

    if (isWritten) {
      isUnanswered = answer.writtenAnswer == null || answer.writtenAnswer!.trim().isEmpty;
      isCorrect = (answer.pointsAwarded ?? 0) > 0;
    } else {
      isCorrect = answer.selectedAnswerIndex == question.correctAnswerIndex;
      isUnanswered = answer.selectedAnswerIndex == -1;
    }

    Color borderColor;
    if (isUnanswered) {
      borderColor = Theme.of(context).colorScheme.outline;
    } else if (isWritten && answer.pointsAwarded == null) {
      borderColor = Colors.orange; // Needs manual grading
    } else if (isCorrect) {
      borderColor = Colors.green;
    } else {
      borderColor = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: borderColor,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '$number. ${question.title}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                '${isWritten ? ((editedGrades[question.id!] ?? answer.pointsAwarded)?.toString() ?? '?') : (isCorrect ? question.points : 0)} / ${question.points} pts',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isWritten) ...[
            Row(
              children: [
                const Text('Award Points: '),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  child: TextFormField(
                    initialValue: (answer.pointsAwarded ?? 0).toString(),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      TextInputFormatter.withFunction((oldValue, newValue) {
                        if (newValue.text.isEmpty) return newValue;
                        final pts = int.tryParse(newValue.text);
                        if (pts == null || pts < 0 || pts > question.points) {
                          return oldValue;
                        }
                        return newValue;
                      }),
                    ],
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onChanged: (val) {
                      var pts = int.tryParse(val);
                      if (pts != null) {
                        setState(() {
                          editedGrades[question.id!] = pts;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text('/ ${question.points}'),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Theme.of(context).colorScheme.outline),
              ),
              child: Text(
                isUnanswered ? 'No answer provided.' : answer.writtenAnswer!,
                style: TextStyle(
                  color: isUnanswered ? Colors.grey : Theme.of(context).colorScheme.onSurface,
                  fontStyle: isUnanswered ? FontStyle.italic : FontStyle.normal,
                ),
              ),
            ),
            if (question.modelAnswer != null && question.modelAnswer!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Model Answer:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(12),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                ),
                child: Text(
                  question.modelAnswer!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ] else ...List.generate(question.answers.length, (i) {
            bool isSelected = i == answer.selectedAnswerIndex;
            bool isCorrectOption = i == question.correctAnswerIndex;

            Color color = Colors.transparent;
            if (isSelected) {
              color = isCorrect
                  ? Colors.green.withValues(alpha: 0.2)
                  : Colors.red.withValues(alpha: 0.2);
            }
            if (isCorrectOption && !isCorrect && !isUnanswered) {
              // Highlight correct answer if user was wrong
              color = Colors.green.withValues(alpha: 0.1);
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
                border: isSelected || isCorrectOption
                    ? Border.all(
                        color: isCorrectOption ? Colors.green : Colors.red,
                        width: isSelected ? 2 : 1,
                      )
                    : null,
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? (isCorrect ? Icons.check_circle : Icons.cancel)
                        : (isCorrectOption
                              ? Icons.check_circle_outline
                              : Icons.radio_button_unchecked),
                    size: 16,
                    color: isSelected
                        ? (isCorrect ? Colors.green : Colors.red)
                        : (isCorrectOption
                              ? Colors.green
                              : Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.5)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(question.answers[i].text)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _saveGrades() async {
    if (editedGrades.isEmpty) return;

    for (var entry in editedGrades.entries) {
      var q = quiz!.questions!.firstWhere((q) => q.id == entry.key);
      if (entry.value < 0 || entry.value > q.points) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Points for "${q.title}" must be between 0 and ${q.points}'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        return;
      }
    }

    setState(() => saving = true);
    try {
      await GetIt.I<QuizService>().gradeSubmission(
        widget.quizId,
        widget.submissionId,
        editedGrades,
        widget.classId,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Grades saved successfully')),
        );
      }
      await _loadData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save grades: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}
