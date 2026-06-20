import 'package:flutter/material.dart';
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
          Text(
            'Score: ${submission!.totalScore} / ${quiz!.totalPoints}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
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

  Map<String, TextEditingController> _gradeControllers = {};

  @override
  void dispose() {
    for (var controller in _gradeControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submitGrade(Question question, SubmissionAnswer answer, String newScoreStr) async {
    int? score = int.tryParse(newScoreStr);
    if (score == null || score < 0 || score > question.points) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a valid score between 0 and ${question.points}.')),
      );
      return;
    }

    try {
      await GetIt.I<QuizService>().gradeSubmissionAnswer(
        widget.quizId,
        widget.submissionId,
        question.id!,
        score,
        widget.classId,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Grade saved successfully')),
      );
      _loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save grade')),
      );
    }
  }

  Widget _buildQuestionResult(
    Question question,
    SubmissionAnswer answer,
    int number,
  ) {
    bool isWritten = question.type == 1;
    bool isCorrect = !isWritten && answer.selectedAnswerIndex == question.correctAnswerIndex;
    bool isUnanswered = isWritten ? (answer.writtenAnswer == null || answer.writtenAnswer!.isEmpty) : answer.selectedAnswerIndex == -1;

    Color borderColor = Theme.of(context).colorScheme.outline;
    if (!isWritten) {
      if (!isUnanswered) {
        borderColor = isCorrect ? Colors.green : Colors.red;
      }
    } else {
      if (answer.isGraded) {
        borderColor = answer.score == question.points ? Colors.green : (answer.score == 0 ? Colors.red : Colors.orange);
      }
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isWritten ? (answer.isGraded ? '${answer.score} / ${question.points} pts' : 'Pending / ${question.points} pts') : (isCorrect ? '${question.points} / ${question.points} pts' : '0 / ${question.points} pts'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isWritten) ...[
            Text('Student\'s Answer:', style: const TextStyle(fontWeight: FontWeight.bold)),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(top: 4, bottom: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(answer.writtenAnswer ?? 'No answer provided'),
            ),
            if (question.modelAnswer != null && question.modelAnswer!.isNotEmpty) ...[
              Text('Model Answer:', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(top: 4, bottom: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(question.modelAnswer!, style: const TextStyle(color: Colors.grey)),
              ),
            ],
            if (answer.aiSuggestedScore != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'AI Suggested Score: ${answer.aiSuggestedScore}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            Row(
              children: [
                const Text('Manual Grade: '),
                const SizedBox(width: 8),
                SizedBox(
                  width: 60,
                  child: TextField(
                    controller: _gradeControllers.putIfAbsent(question.id!, () => TextEditingController(text: answer.isGraded ? answer.score.toString() : '')),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      isDense: true,
                      contentPadding: EdgeInsets.all(8),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text('/ ${question.points}'),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => _submitGrade(question, answer, _gradeControllers[question.id!]!.text),
                  child: const Text('Save'),
                ),
              ],
            ),
          ] else
            ...List.generate(question.answers.length, (i) {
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
}
