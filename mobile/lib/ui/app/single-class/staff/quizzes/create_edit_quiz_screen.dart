import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/exceptions/quiz_exception.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/add_question_screen.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class CreateEditQuizScreen extends StatefulWidget {
  const CreateEditQuizScreen({super.key, this.quiz, this.classId = 'single'});

  final Quiz? quiz;
  final String classId;

  @override
  State<CreateEditQuizScreen> createState() => _CreateEditQuizScreenState();
}

class _CreateEditQuizScreenState extends State<CreateEditQuizScreen> {
  final titleController = TextEditingController();
  final timeLimitController = TextEditingController();
  final startsAtController = TextEditingController();
  final endsAtController = TextEditingController();

  DateTime? startsAt;
  DateTime? endsAt;
  bool isPublished = false;

  List<Question> questions = [];
  bool isLoading = false;
  bool isSubmitting = false;
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.quiz != null) {
      _fetchQuizDetails();
    } else {
      // Defaults
      startsAt = DateTime.now();
      endsAt = DateTime.now().add(const Duration(hours: 1));
      _updateDateControllers();
    }
  }

  Future<void> _fetchQuizDetails() async {
    setState(() => isLoading = true);
    try {
      var fullQuiz = await GetIt.I<QuizService>().getQuiz(widget.quiz!.id);
      if (mounted) {
        GetIt.I<AnalyticsService>().trackEvent(
          'fetch_quiz_details',
          parameters: {'status': 'success'},
        );
        setState(() {
          titleController.text = fullQuiz.title;
          timeLimitController.text =
              fullQuiz.timeLimitInMinutes?.toString() ?? '';
          isPublished = fullQuiz.isPublished;
          startsAt = fullQuiz.startsAt;
          endsAt = fullQuiz.endsAt;
          questions = fullQuiz.questions ?? [];
          _updateDateControllers();
          isLoading = false;
        });
      }
    } catch (e) {
      GetIt.I<AnalyticsService>().trackEvent(
        'fetch_quiz_details',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        setState(() => isLoading = false);
        Navigator.pop(context); // Close if failed
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load quiz details')),
        );
      }
    }
  }

  void _updateDateControllers() {
    if (startsAt != null) {
      startsAtController.text = DateFormat(
        'dd/MM/yyyy HH:mm',
      ).format(startsAt!);
    }
    if (endsAt != null) {
      endsAtController.text = DateFormat('dd/MM/yyyy HH:mm').format(endsAt!);
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    timeLimitController.dispose();
    startsAtController.dispose();
    endsAtController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime(bool isStart) async {
    var initial = isStart
        ? (startsAt ?? DateTime.now())
        : (endsAt ?? DateTime.now());
    var date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime(2100),
    );
    if (date == null) return;

    if (!mounted) return;

    var time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;

    var result = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() {
      if (isStart) {
        startsAt = result;
      } else {
        endsAt = result;
      }
      _updateDateControllers();
    });
  }

  Future<void> _addOrEditQuestion({Question? question, int? index}) async {
    var result = await Navigator.push<Question>(
      context,
      MaterialPageRoute(builder: (_) => AddQuestionScreen(question: question)),
    );

    GetIt.I<AnalyticsService>().trackEvent(
      'add_or_edit_question',
      parameters: {'status': 'success'},
    );

    if (result != null) {
      setState(() {
        if (index != null) {
          questions[index] = result;
        } else {
          questions.add(result);
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;
    if (startsAt == null || endsAt == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Dates are required')));
      return;
    }
    if (endsAt!.isBefore(startsAt!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date must be after start date')),
      );
      return;
    }
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one question')),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      if (widget.quiz == null) {
        await GetIt.I<QuizService>().createQuiz(
          titleController.text.trim(),
          isPublished,
          startsAt!,
          endsAt!,
          int.tryParse(timeLimitController.text.trim()) ?? 0,
          questions,
          widget.classId,
        );
      } else {
        await GetIt.I<QuizService>().updateQuiz(
          widget.quiz!.id,
          titleController.text.trim(),
          isPublished,
          startsAt!,
          endsAt!,
          int.tryParse(timeLimitController.text.trim()) ?? 0,
          questions,
          widget.classId,
        );
      }
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_or_update_quiz',
        parameters: {'status': 'success'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          text: widget.quiz == null
              ? 'Quiz created successfully'
              : 'Quiz updated successfully',
          onComplete: (_) {
            Navigator.pop(context, true); // Return true to signal refresh
          },
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_or_update_quiz',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        String msg = 'Failed to save quiz';
        if (e is QuizUpdateFailed) msg = e.message;
        if (e is OfflineException) msg = e.message;
        
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: msg,
          onComplete: (_) {},
        );
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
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
                    widget.quiz == null ? 'Create Quiz' : 'Edit Quiz',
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
                        labelText: 'Quiz Title',
                        hintText: 'Midterm Exam',
                        controller: titleController,
                        textInputAction: TextInputAction.next,
                        validator: (val) =>
                            val!.trim().isEmpty ? 'Title is required' : null,
                      ),
                      const SizedBox(height: 20),
                      ThemedInputField(
                        labelText: 'Start Date & Time',
                        hintText: 'Select date',
                        controller: startsAtController,
                        textInputAction: TextInputAction.next,
                        readonly: true,
                        suffixIcon: Icons.calendar_today,
                        ontap: () => _pickDateTime(true),
                        validator: (val) =>
                            val!.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 20),
                      ThemedInputField(
                        labelText: 'End Date & Time',
                        hintText: 'Select date',
                        controller: endsAtController,
                        textInputAction: TextInputAction.next,
                        readonly: true,
                        suffixIcon: Icons.calendar_today,
                        ontap: () => _pickDateTime(false),
                        validator: (val) =>
                            val!.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 20),
                      ThemedInputField(
                        labelText: 'Time Limit (Minutes)',
                        hintText: '60',
                        controller: timeLimitController,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.number,
                        validator: (val) {
                          if (val!.trim().isEmpty) return 'Required';
                          if (int.tryParse(val) == null) {
                            return 'Must be a number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: Theme.of(
                          context,
                        ).colorScheme.primary.withAlpha(204),
                        checkColor: Theme.of(context).colorScheme.surface,
                        title: Text(
                          "Published",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 16,
                          ),
                        ),
                        value: isPublished,
                        onChanged: (value) {
                          setState(() {
                            isPublished = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Questions (${questions.length})',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () => _addOrEditQuestion(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: questions.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          var q = questions[index];
                          return Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ListTile(
                              title: Text(q.title),
                              subtitle: Text('${q.points} points'),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  setState(() {
                                    questions.removeAt(index);
                                  });
                                },
                              ),
                              onTap: () =>
                                  _addOrEditQuestion(question: q, index: index),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(fullscreenSpacing),
              child: PrimaryButton(
                text: widget.quiz == null ? 'Create Quiz' : 'Update Quiz',
                onPressed: _submit,
                enabled: !isSubmitting,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
