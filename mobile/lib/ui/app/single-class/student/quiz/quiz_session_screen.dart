import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/student/quiz/quiz_session_cubit.dart';
import 'package:yaspo_mobile/cubit/student/quiz/quiz_session_state.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/quiz/quiz_result_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';
import 'package:yaspo_mobile/model/quiz/quiz_session.dart';

class QuizSessionScreen extends StatelessWidget {
  final String quizId;

  const QuizSessionScreen({super.key, required this.quizId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => QuizSessionCubit()..startSession(quizId),
      child: BlocListener<QuizSessionCubit, QuizSessionState>(
        listener: (context, state) {
          if (state is QuizSessionSubmitted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => QuizResultScreen(
                  quizId: quizId,
                  score: state.score,
                ),
              ),
            );
          } else if (state is QuizSessionError) {
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is QuizSessionLoaded && state.submissionError != null) {
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.submissionError!)),
            );
          }
        },
        child: BlocBuilder<QuizSessionCubit, QuizSessionState>(
          builder: (context, state) {
            if (state is QuizSessionLoading || state is QuizSessionInitial) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            } else if (state is QuizSessionError) {
               return Scaffold(
                 appBar: AppBar(title: const Text('Error')),
                 body: Center(child: Text(state.message)),
               );
            } else if (state is QuizSessionLoaded) {
              return _QuizContent(state: state);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _QuizContent extends StatelessWidget {
  final QuizSessionLoaded state;

  const _QuizContent({required this.state});

  @override
  Widget build(BuildContext context) {
    var session = state.session;
    var currentQuestion = session.questions[state.currentQuestionIndex];
    var selectedAnswerId = state.answers[currentQuestion.id];
    var isLastQuestion = state.currentQuestionIndex == session.questions.length - 1;

    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        var shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit Quiz?'),
            content: const Text('Your progress will be lost if you exit properly.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Exit'),
              ),
            ],
          ),
        );
        return shouldPop ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(session.title),
          automaticallyImplyLeading: false,
          actions: [
            // Maybe show timer here?
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(fullscreenSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Progress indicator
              LinearProgressIndicator(
                value: (state.currentQuestionIndex + 1) / session.questions.length,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              ),
              const SizedBox(height: 24),
              // Question Title
              Text(
                'Question ${state.currentQuestionIndex + 1} of ${session.questions.length}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                currentQuestion.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 24),
              // Answers
              Expanded(
                child: ListView.separated(
                  itemCount: currentQuestion.answers.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    var answer = currentQuestion.answers[index];
                    var isSelected = selectedAnswerId == answer.id;
                    return _AnswerCard(
                      answer: answer,
                      isSelected: isSelected,
                      onTap: () {
                        context.read<QuizSessionCubit>().selectAnswer(
                          currentQuestion.id,
                          answer.id,
                        );
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              // Navigation
              Row(
                children: [
                  if (state.currentQuestionIndex > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          context.read<QuizSessionCubit>().previousQuestion();
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 50),
                        ),
                        child: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      onPressed: state.isSubmitting
                          ? null
                          : () {
                              if (isLastQuestion) {
                                context.read<QuizSessionCubit>().submit();
                              } else {
                                context.read<QuizSessionCubit>().nextQuestion();
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 50),
                      ),
                      child: state.isSubmitting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(isLastQuestion ? 'Submit' : 'Next'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  final SessionAnswer answer;
  final bool isSelected;
  final VoidCallback onTap;

  const _AnswerCard({
    required this.answer,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.surface,
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Radio<String>(
              value: answer.id,
              // ignore: deprecated_member_use
              groupValue: isSelected ? answer.id : null,
              // ignore: deprecated_member_use
              onChanged: (_) => onTap(),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                answer.text,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
