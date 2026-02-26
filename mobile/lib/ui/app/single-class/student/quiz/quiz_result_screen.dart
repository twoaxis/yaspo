import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/model/quiz/quiz_result.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class QuizResultScreen extends StatefulWidget {
  final String quizId;
  final QuizResult? result;

  const QuizResultScreen({super.key, required this.quizId, this.result});

  @override
  State<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends State<QuizResultScreen> {
  QuizResult? _result;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.result != null) {
      _result = widget.result;
    } else {
      _fetchResult();
    }
  }

  Future<void> _fetchResult() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      var result = await GetIt.I<QuizService>().getQuizScore(widget.quizId);
      if (mounted) {
        setState(() {
          _result = result;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load result';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Result'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchResult,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_result == null) {
      return const SizedBox.shrink();
    }

    var percentage = _result!.totalPoints > 0
        ? (_result!.score / _result!.totalPoints * 100).toStringAsFixed(1)
        : '0';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.primaryContainer,
          ),
          child: Column(
            children: [
              Text(
                '${_result!.score} / ${_result!.totalPoints}',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Score',
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Text(
          'You scored $percentage%',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const Spacer(),
        PrimaryButton(
          text: 'Back to Quizzes',
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
