import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/util/plan_util.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AddQuestionScreen extends StatefulWidget {
  const AddQuestionScreen({super.key, this.question});

  final Question? question;

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final titleController = TextEditingController();
  final pointsController = TextEditingController();
  final modelAnswerController = TextEditingController();
  List<TextEditingController> answerControllers = [];
  int selectedAnswerIndex = 0;
  int questionType = 0; // 0 = MCQ, 1 = Written
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.question != null) {
      titleController.text = widget.question!.title;
      pointsController.text = widget.question!.points.toString();
      modelAnswerController.text = widget.question!.modelAnswer ?? '';
      selectedAnswerIndex = widget.question!.correctAnswerIndex;
      questionType = widget.question!.type;
      for (var answer in widget.question!.answers) {
        answerControllers.add(TextEditingController(text: answer.text));
      }
    } else {
      // Default 2 options
      answerControllers.add(TextEditingController());
      answerControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    pointsController.dispose();
    modelAnswerController.dispose();
    for (var c in answerControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    setState(() {
      answerControllers.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    if (answerControllers.length <= 2) return; // Min 2 options
    setState(() {
      answerControllers[index].dispose();
      answerControllers.removeAt(index);
      if (selectedAnswerIndex >= index && selectedAnswerIndex > 0) {
        selectedAnswerIndex--;
      }
      if (selectedAnswerIndex >= answerControllers.length) {
        selectedAnswerIndex = answerControllers.length - 1;
      }
    });
  }

  void _save() {
    if (!formKey.currentState!.validate()) return;

    if (questionType == 0) {
      for (var controller in answerControllers) {
        if (controller.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('All options must be filled')),
          );
          return;
        }
      }
    }

    // Sync answers list with controllers
    // If editing, we might want to preserve IDs if possible, but the order might change if we removed/added in middle.
    // Simpler approach: Reconstruct list. If editing and count matches and we assume order preserved, we can try to reuse ID.
    // But since we can remove from middle, index mapping is hard.
    // However, for Quiz creation, IDs don't matter much until saved.
    // If we are editing an existing question from API, we should preserve IDs.
    // But `AddQuestionScreen` just returns a `Question` object.

    // Let's assume we just create new Answer objects with text.
    // If we want to support editing existing questions with IDs, we need to track IDs along with controllers.

    List<Answer> newAnswers = [];
    // If we have existing answers, we try to match by index if length matches? No that's risky.
    // For now, let's just create new objects. The API handles updates by ID usually but here we might send full list?
    // The API `PUT /quizzes` expects strings for answers.
    // The `PATCH /quizzes/{id}` expects strings too.
    // Wait, `GET` returns objects with IDs.
    // If I change an answer, does it update the object or create new one?
    // If I send list of strings, backend likely recreates them or diffs them.
    // So ID on Answer might not be crucial for sending back, only for receiving.

    // Wait, `PATCH` example shows `answers` as list of strings.
    // So IDs for answers are likely ignored or not sent in update.

    for (int i = 0; i < answerControllers.length; i++) {
      newAnswers.add(Answer(text: answerControllers[i].text.trim()));
    }

    var question = Question(
      id: widget.question?.id,
      title: titleController.text.trim(),
      correctAnswerIndex: questionType == 0 ? selectedAnswerIndex : 0,
      points: int.tryParse(pointsController.text.trim()) ?? 1,
      type: questionType,
      modelAnswer: modelAnswerController.text.trim(),
      answers: questionType == 0 ? newAnswers : [],
    );

    Navigator.pop(context, question);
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
                  Text(
                    widget.question == null ? 'Add Question' : 'Edit Question',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: fullscreenSpacing,
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ThemedInputField(
                        labelText: 'Question Title',
                        hintText: 'What is the capital of France?',
                        controller: titleController,
                        textInputAction: TextInputAction.next,
                        validator: (val) =>
                            val!.trim().isEmpty ? 'Title is required' : null,
                      ),
                      const SizedBox(height: 20),
                      ThemedInputField(
                        labelText: 'Points',
                        hintText: '1',
                        controller: pointsController,
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.number,
                        validator: (val) {
                          if (val!.trim().isEmpty) return 'Points required';
                          if (int.tryParse(val) == null) {
                            return 'Must be a number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Question Type',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<int>(
                              title: const Text('Multiple Choice'),
                              value: 0,
                              groupValue: questionType,
                              onChanged: (val) {
                                setState(() => questionType = val!);
                              },
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<int>(
                              title: const Text('Written'),
                              value: 1,
                              groupValue: questionType,
                              onChanged: (val) {
                                setState(() => questionType = val!);
                              },
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (questionType == 0) ...[
                        Text(
                          'Options',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: answerControllers.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return Row(
                            children: [
                              Radio<int>(
                                value: index,
                                // ignore: deprecated_member_use
                                groupValue: selectedAnswerIndex,
                                // ignore: deprecated_member_use
                                onChanged: (val) {
                                  setState(() {
                                    selectedAnswerIndex = val!;
                                  });
                                },
                              ),
                              Expanded(
                                child: ThemedInputField(
                                  labelText: 'Option ${index + 1}',
                                  hintText: 'Enter option',
                                  controller: answerControllers[index],
                                  textInputAction: TextInputAction.done,
                                  validator: (val) =>
                                      val!.trim().isEmpty ? 'Required' : null,
                                ),
                              ),
                              if (answerControllers.length > 2)
                                IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  color: Colors.red,
                                  onPressed: () => _removeOption(index),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: _addOption,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Option'),
                      ),
                      ] else ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            'Students will provide a written answer for this question.',
                            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
                          ),
                        ),
                        if (PlanUtil.isAIQuizAllowed(context.watch<UserCubit>().state?.tenant?.plan)) ...[
                          const SizedBox(height: 16),
                          ThemedInputField(
                            labelText: 'Model Answer (Optional - used for AI grading)',
                            hintText: 'Enter an ideal answer...',
                            controller: modelAnswerController,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.done,
                          ),
                        ],
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(fullscreenSpacing),
              child: PrimaryButton(text: 'Save Question', onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }
}
