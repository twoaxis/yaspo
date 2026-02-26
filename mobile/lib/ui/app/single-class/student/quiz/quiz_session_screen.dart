import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/quiz/quiz_session_cubit.dart';
import 'package:yaspo_mobile/cubit/quiz/quiz_session_state.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/quiz/quiz_result_screen.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class QuizSessionScreen extends StatefulWidget {
  final String quizId;
  const QuizSessionScreen({super.key, required this.quizId});

  @override
  State<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends State<QuizSessionScreen> {
  late QuizSessionCubit _cubit;
  Timer? _timer;
  Duration _timeLeft = Duration.zero;
  bool _userConfirmedPop = false;

  @override
  void initState() {
    super.initState();
    _cubit = QuizSessionCubit();
    _cubit.startQuiz(widget.quizId);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cubit.close();
    super.dispose();
  }

  void _startTimer(DateTime endTime) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      var now = DateTime.now();
      var difference = endTime.difference(now);
      if (difference.isNegative) {
        _timer?.cancel();
        if (mounted) {
          setState(() {
            _timeLeft = Duration.zero;
          });
          _cubit.submitQuiz();
        }
      } else {
        if (mounted) {
          setState(() {
            _timeLeft = difference;
          });
        }
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    var twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    var twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  Future<bool> _confirmQuit() async {
    return (await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Quit Quiz?'),
            content: const Text(
                'Are you sure you want to quit? Your progress will be lost.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Quit'),
              ),
            ],
          ),
        )) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocListener<QuizSessionCubit, QuizSessionState>(
        listener: (context, state) {
          if (state.session != null && _timer == null) {
            _startTimer(state.session!.endTime);
          }
          if (state.result != null) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => QuizResultScreen(
                  quizId: widget.quizId,
                  result: state.result,
                ),
              ),
            );
          }
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error!)),
            );
          }
        },
        child: BlocBuilder<QuizSessionCubit, QuizSessionState>(
          builder: (context, state) {
            var safeToPop = state.session == null || state.result != null;
            return PopScope(
              canPop: safeToPop || _userConfirmedPop,
              onPopInvokedWithResult: (didPop, result) async {
                if (didPop) return;
                if (state.submitting) return;

                var confirm = await _confirmQuit();
                if (confirm && context.mounted) {
                  setState(() {
                    _userConfirmedPop = true;
                  });
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (context.mounted) Navigator.of(context).pop();
                  });
                }
              },
              child: Scaffold(
                appBar: AppBar(
                  title: Text(state.session?.title ?? 'Quiz'),
                  actions: [
                    if (state.session != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: Center(
                          child: Text(
                            _formatDuration(_timeLeft),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _timeLeft.inMinutes < 5
                                  ? Theme.of(context).colorScheme.error
                                  : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                body: state.loading
                    ? const Center(child: CircularProgressIndicator())
                    : state.session == null
                        ? const SizedBox.shrink()
                        : Column(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  padding:
                                      const EdgeInsets.all(fullscreenSpacing),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Question ${state.currentQuestionIndex + 1} of ${state.session!.questions.length}',
                                        style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.6),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        state
                                            .session!
                                            .questions[
                                                state.currentQuestionIndex]
                                            .title,
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      ...List.generate(
                                          state
                                              .session!
                                              .questions[
                                                  state.currentQuestionIndex]
                                              .answers
                                              .length, (index) {
                                        var question = state.session!
                                            .questions[state.currentQuestionIndex];
                                        var answer = question.answers[index];
                                        var isSelected =
                                            state.answers[question.id] == index;
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 12),
                                          child: InkWell(
                                            onTap: () {
                                              _cubit.selectAnswer(
                                                  question.id!, index);
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.all(16),
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? Theme.of(context)
                                                        .colorScheme
                                                        .primaryContainer
                                                    : Theme.of(context)
                                                        .cardColor,
                                                border: Border.all(
                                                  color: isSelected
                                                      ? Theme.of(context)
                                                          .colorScheme
                                                          .primary
                                                      : Theme.of(context)
                                                          .colorScheme
                                                          .outline,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                children: [
                                                  Container(
                                                    width: 24,
                                                    height: 24,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? Theme.of(context)
                                                                .colorScheme
                                                                .primary
                                                            : Theme.of(context)
                                                                .colorScheme
                                                                .outline,
                                                        width: 2,
                                                      ),
                                                      color: isSelected
                                                          ? Theme.of(context)
                                                              .colorScheme
                                                              .primary
                                                          : Colors.transparent,
                                                    ),
                                                    child: isSelected
                                                        ? Icon(
                                                            Icons.check,
                                                            size: 16,
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .onPrimary,
                                                          )
                                                        : null,
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Text(
                                                      answer.text,
                                                      style: TextStyle(
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurface,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.all(fullscreenSpacing),
                                child: Row(
                                  children: [
                                    if (state.currentQuestionIndex > 0)
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: _cubit.previousQuestion,
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 16),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8)),
                                          ),
                                          child: const Text('Previous'),
                                        ),
                                      ),
                                    if (state.currentQuestionIndex > 0)
                                      const SizedBox(width: 16),
                                    Expanded(
                                      child: PrimaryButton(
                                        onPressed: () {
                                          if (state.currentQuestionIndex <
                                              state.session!.questions.length -
                                                  1) {
                                            _cubit.nextQuestion();
                                          } else {
                                            _cubit.submitQuiz();
                                          }
                                        },
                                        text: state.currentQuestionIndex <
                                                state.session!.questions
                                                        .length -
                                                    1
                                            ? 'Next'
                                            : (state.submitting
                                                ? 'Submitting...'
                                                : 'Submit'),
                                        enabled: !state.submitting,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
              ),
            );
          },
        ),
      ),
    );
  }
}
