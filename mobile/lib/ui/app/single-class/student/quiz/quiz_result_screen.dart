import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';

class QuizResultScreen extends StatefulWidget {
  final String quizId;
  final String quizTitle;
  final QuizResult? initialResult;
  final String classId;

  const QuizResultScreen({
    super.key,
    required this.quizId,
    required this.quizTitle,
    this.initialResult,
    this.classId = 'single',
  });

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  late Future<QuizResult> _resultFuture;

  @override
  void initState() {
    super.initState();
    if (widget.initialResult != null) {
      _resultFuture = Future.value(widget.initialResult);
    } else {
      _resultFuture = GetIt.I<QuizService>().getScore(widget.quizId, widget.classId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Result')),
      body: FutureBuilder<QuizResult>(
        future: _resultFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                '''Failed to load results.
${snapshot.error}''',
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            );
          }

          var result = snapshot.data!;
          var percentage = (result.score / result.totalPoints * 100).round();

          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.quizTitle,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 200,
                        height: 200,
                        child: CircularProgressIndicator(
                          value: result.score / result.totalPoints,
                          strokeWidth: 12,
                          color: _getScoreColor(percentage),
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.outline.withValues(alpha: 0.2),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            '$percentage%',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Score: ${result.score} / ${result.totalPoints}',
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 60),
                  PrimaryButton(
                    onPressed: () => Navigator.pop(context),
                    text: 'Back to Quizzes',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getScoreColor(int percentage) {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 50) return Colors.orange;
    return Colors.red;
  }
}
