import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/model/quiz/quiz_session.dart';

class QuizResultScreen extends StatefulWidget {
  final String quizId;
  final QuizScore? score;

  const QuizResultScreen({
    super.key,
    required this.quizId,
    this.score,
  });

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  late Future<QuizScore> _scoreFuture;

  @override
  void initState() {
    super.initState();
    if (widget.score != null) {
      _scoreFuture = Future.value(widget.score);
    } else {
      _scoreFuture = GetIt.I<QuizService>().getQuizScore(widget.quizId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Result'),
        leading: BackButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: FutureBuilder<QuizScore>(
        future: _scoreFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            var score = snapshot.data!;
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Your Score',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${score.score} / ${score.totalPoints}',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('Back to Quizzes'),
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: Text('No data'));
          }
        },
      ),
    );
  }
}
