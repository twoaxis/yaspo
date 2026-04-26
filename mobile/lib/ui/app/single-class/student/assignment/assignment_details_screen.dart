import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/cubit/assignment/assignment_cubit.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AssignmentDetailsScreen extends StatefulWidget {
  final Assignment assignment;
  final String classId;

  const AssignmentDetailsScreen({super.key, required this.assignment, this.classId = 'single'});

  @override
  State<AssignmentDetailsScreen> createState() =>
      _AssignmentDetailsScreenState();
}

class _AssignmentDetailsScreenState extends State<AssignmentDetailsScreen> {
  PlatformFile? _selectedFile;
  bool isSubmitting = false;
  double progress = 0.0;

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'zip'],
    );

    if (result != null) {
      setState(() {
        _selectedFile = result.files.first;
      });
    }
  }

  Future<void> _submit() async {
    if (_selectedFile != null && _selectedFile!.path != null) {
      setState(() {
        isSubmitting = true;
        progress = 0.0;
      });

      String mimeType = 'application/octet-stream';
      if (_selectedFile!.extension == 'pdf') {
        mimeType = 'application/pdf';
      } else if (_selectedFile!.extension == 'zip') {
        mimeType = 'application/zip';
      }

      try {
        await GetIt.I<AssignmentService>().submitAssignment(
          widget.assignment.id,
          _selectedFile!.path!,
          _selectedFile!.size,
          mimeType,
          (sent, total) {
            if (mounted) {
              setState(() {
                progress = sent / total;
              });
            }
          },
          widget.classId,
        );
        await GetIt.I<AnalyticsService>().trackEvent(
          'submit_assignment',
          parameters: {'status': 'success'},
        );

        // Update local list in Cubit
        if (mounted) {
          context.read<AssignmentCubit>().updateAssignment(
            Assignment(
              id: widget.assignment.id,
              title: widget.assignment.title,
              description: widget.assignment.description,
              author: widget.assignment.author,
              maxGrade: widget.assignment.maxGrade,
              dueDate: widget.assignment.dueDate,
              submitted: true,
            ),
          );

          showTimedModalNotice(
            context: context,
            duration: const Duration(seconds: 3),
            icon: Icons.check_circle_outline,
            iconColor: Theme.of(context).colorScheme.tertiary,
            text: 'Assignment submitted successfully!',
            onComplete: (_) {
              if (mounted) {
                Navigator.pop(context);
              }
            },
          );
        }
      } catch (e) {
        await GetIt.I<AnalyticsService>().trackEvent(
          'submit_assignment',
          parameters: {'status': 'failed'},
        );
        if (mounted) {
          showTimedModalNotice(
            context: context,
            duration: const Duration(seconds: 3),
            icon: Icons.error_outline_outlined,
            iconColor: Theme.of(context).colorScheme.error,
            text: e.toString(),
            onComplete: (_) {},
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            isSubmitting = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.assignment.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(fullscreenSpacing),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.assignment.submitted) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Theme.of(
                          context,
                        ).colorScheme.onTertiaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Turned In',
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).colorScheme.onTertiaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              Text(
                'Due Date',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(widget.assignment.dueDate),
              const SizedBox(height: 16),

              Text(
                'Max Grade',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text('${widget.assignment.maxGrade}'),
              const SizedBox(height: 16),

              Text(
                'Description',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    widget.assignment.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),

              if (_selectedFile != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.insert_drive_file,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedFile!.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${(_selectedFile!.size / 1024).toStringAsFixed(1)} KB',
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: isSubmitting
                            ? null
                            : () {
                                setState(() {
                                  _selectedFile = null;
                                });
                              },
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              if (isSubmitting) ...[
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 8),
                Center(child: Text('${(progress * 100).toStringAsFixed(1)}%')),
                const SizedBox(height: 24),
              ] else if (!widget.assignment.submitted) ...[
                Center(
                  child: PrimaryButton(
                    text: _selectedFile == null
                        ? 'Select File'
                        : 'Submit Assignment',
                    onPressed: () {
                      if (_selectedFile == null) {
                        _pickFile();
                      } else {
                        _submit();
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
