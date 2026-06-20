import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/cubit/quiz/quiz_session_cubit.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/quiz/quiz_result_screen.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';

class QuizSessionScreen extends StatefulWidget {
  final Quiz quiz;
  final String classId;

  const QuizSessionScreen({
    super.key,
    required this.quiz,
    this.classId = 'single',
  });

  @override
  State<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends State<QuizSessionScreen> {
  late QuizSessionCubit _sessionCubit;
  Timer? _timer;
  late DateTime _endTime;
  Duration _timeLeft = Duration.zero;
  bool _initialized = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _startQuizSession();
  }

  Future<void> _startQuizSession() async {
    try {
      var quizData = await GetIt.I<QuizService>().startQuiz(
        widget.quiz.id,
        widget.classId,
      );
      if (mounted) {
        setState(() {
          _sessionCubit = QuizSessionCubit(quizData);
          // start_time maps to startsAt in Quiz.fromJson
          var sessionStartTime = quizData.startsAt;
          var sessionEndTime = quizData.endsAt!;

          if (sessionStartTime != null) {
            var localNow = DateTime.now().toUtc();
            var clockSkew = sessionStartTime.difference(localNow);
            _endTime = sessionEndTime.subtract(clockSkew);
          } else {
            _endTime = sessionEndTime;
          }

          _timeLeft = _endTime.difference(DateTime.now().toUtc());
          _initialized = true;
          _loading = false;
        });
        _startTimer();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        _showErrorDialog('''Failed to start quiz session.
$e''', forceExit: true);
      }
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      var diff = _endTime.difference(DateTime.now().toUtc());
      if (diff.isNegative) {
        _timer?.cancel();
        _submitQuiz();
      } else {
        setState(() {
          _timeLeft = diff;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_initialized) _sessionCubit.close();
    super.dispose();
  }

  Future<void> _submitQuiz() async {
    if (!_initialized || _sessionCubit.state.submitting) return;

    _sessionCubit.setSubmitting(true);
    try {
      var answers = _sessionCubit.state.answers.entries
          .map((e) => {
                'questionId': e.key,
                'selectedAnswerIndex': e.value['selectedAnswerIndex'],
                'writtenAnswer': e.value['writtenAnswer']
              })
          .toList();

      var result = await GetIt.I<QuizService>().submitQuiz(
        widget.quiz.id,
        answers,
        widget.classId,
      );

      await GetIt.I<AnalyticsService>().trackEvent(
        'submit_quiz',
        parameters: {'status': 'success'},
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => QuizResultScreen(
              quizId: widget.quiz.id,
              quizTitle: widget.quiz.title,
              initialResult: result,
              classId: widget.classId,
            ),
          ),
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'submit_quiz',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        _sessionCubit.setSubmitting(false);
        var is403 = e.toString().contains('403');
        var message = is403
            ? 'Time is up! Your quiz session has ended.'
            : 'Failed to submit quiz.\n$e';
        _showErrorDialog(message, forceExit: is403);
      }
    }
  }

  void _showErrorDialog(String message, {bool forceExit = false}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (forceExit) Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(d.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(d.inSeconds.remainder(60));
    if (d.inHours > 0) {
      return "${twoDigits(d.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
    }
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.quiz.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (!_initialized) return const SizedBox.shrink();

    return BlocProvider.value(
      value: _sessionCubit,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          var shouldPop = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Discard Quiz?'),
              content: const Text(
                'Leaving now will not submit your answers. Are you sure?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    'Leave',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          );
          if (shouldPop ?? false) {
            if (context.mounted) Navigator.pop(context);
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.quiz.title, style: const TextStyle(fontSize: 16)),
                Text(
                  _formatDuration(_timeLeft),
                  style: TextStyle(
                    fontSize: 14,
                    color: _timeLeft.inMinutes < 1
                        ? Colors.red
                        : Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.grid_view),
                onPressed: _showQuestionNavigator,
              ),
            ],
          ),
          body: BlocBuilder<QuizSessionCubit, QuizSessionState>(
            builder: (context, state) {
              var question = state.quiz.questions![state.currentQuestionIndex];
              return Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Question ${state.currentQuestionIndex + 1} / ${state.quiz.questions!.length}',
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.6),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      question.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Expanded(
                      child: question.type == 1
                          ? TextField(
                              maxLines: 10,
                              decoration: InputDecoration(
                                hintText: 'Type your answer here...',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              controller: TextEditingController(
                                text: state.answers[question.id]?['writtenAnswer'] ?? '',
                              )..selection = TextSelection.fromPosition(
                                  TextPosition(offset: (state.answers[question.id]?['writtenAnswer'] ?? '').length),
                                ),
                              onChanged: (text) => _sessionCubit.answerWrittenQuestion(
                                question.id!,
                                text,
                              ),
                            )
                          : ListView.separated(
                              itemCount: question.answers.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 16),
                              itemBuilder: (context, index) {
                                var answer = question.answers[index];
                                var isSelected = state.answers[question.id]?['selectedAnswerIndex'] == index;
                                return InkWell(
                                  onTap: () => _sessionCubit.answerQuestion(
                                    question.id!,
                                    index,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSelected
                                            ? Theme.of(context).colorScheme.primary
                                            : Theme.of(context).colorScheme.outline,
                                        width: isSelected ? 2 : 1,
                                      ),
                                      color: isSelected
                                          ? Theme.of(context).colorScheme.primary
                                                .withValues(alpha: 0.1)
                                          : null,
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          String.fromCharCode(65 + index),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: isSelected
                                                ? Theme.of(
                                                    context,
                                                  ).colorScheme.primary
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(child: Text(answer.text)),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 24),
                    _buildNavigationButtons(state),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationButtons(QuizSessionState state) {
    var isLast = state.currentQuestionIndex == state.quiz.questions!.length - 1;
    return Row(
      children: [
        if (state.currentQuestionIndex > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: _sessionCubit.previousQuestion,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Previous'),
            ),
          ),
        if (state.currentQuestionIndex > 0) const SizedBox(width: 16),
        Expanded(
          child: PrimaryButton(
            text: isLast
                ? (state.submitting ? 'Submitting...' : 'Submit')
                : 'Next',
            enabled: !state.submitting,
            onPressed: isLast ? _submitQuiz : _sessionCubit.nextQuestion,
          ),
        ),
      ],
    );
  }

  void _showQuestionNavigator() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: _sessionCubit,
          child: BlocBuilder<QuizSessionCubit, QuizSessionState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jump to Question',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    GridView.builder(
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 5,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                          ),
                      itemCount: state.quiz.questions!.length,
                      itemBuilder: (context, index) {
                        var questionId = state.quiz.questions![index].id;
                        var isAnswered = state.answers.containsKey(questionId);
                        var isCurrent = state.currentQuestionIndex == index;
                        return InkWell(
                          onTap: () {
                            _sessionCubit.goToQuestion(index);
                            Navigator.pop(context);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: isCurrent
                                  ? Theme.of(context).colorScheme.primary
                                  : (isAnswered
                                        ? Theme.of(
                                            context,
                                          ).colorScheme.primaryContainer
                                        : Theme.of(context).colorScheme.outline
                                              .withValues(alpha: 0.1)),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isCurrent ? Colors.white : null,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
