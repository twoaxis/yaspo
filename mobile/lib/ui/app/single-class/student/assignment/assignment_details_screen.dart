import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/assignment/assignment_cubit.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';

class AssignmentDetailsScreen extends StatefulWidget {
  final Assignment assignment;

  const AssignmentDetailsScreen({super.key, required this.assignment});

  @override
  State<AssignmentDetailsScreen> createState() => _AssignmentDetailsScreenState();
}

class _AssignmentDetailsScreenState extends State<AssignmentDetailsScreen> {
  PlatformFile? _selectedFile;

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

  void _submit() {
    if (_selectedFile != null && _selectedFile!.path != null) {
      String mimeType = 'application/octet-stream';
      if (_selectedFile!.extension == 'pdf') {
        mimeType = 'application/pdf';
      } else if (_selectedFile!.extension == 'zip') {
        mimeType = 'application/zip';
      }

      context.read<AssignmentCubit>().submitAssignment(
        widget.assignment.id,
        _selectedFile!.path!,
        _selectedFile!.size,
        mimeType,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AssignmentCubit, AssignmentState>(
      listener: (context, state) {
        if (state is AssignmentSubmissionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Assignment submitted successfully!')),
          );
          Navigator.pop(context);
        } else if (state is AssignmentSubmissionError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${state.message}')),
          );
        }
      },
      builder: (context, state) {
        bool isSubmitting = state is AssignmentSubmitting;
        double progress = 0.0;
        if (state is AssignmentSubmitting) {
          progress = state.progress;
        }

        return Scaffold(
          appBar: AppBar(title: Text(widget.assignment.title)),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.assignment.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                Text('Max Grade: ${widget.assignment.maxGrade}'),
                Text('Due Date: ${widget.assignment.dueDate}'),
                const SizedBox(height: 32),
                if (_selectedFile != null) ...[
                  Text('Selected File: ${_selectedFile!.name}'),
                  Text('Size: ${_selectedFile!.size} bytes'),
                  const SizedBox(height: 16),
                ],
                if (isSubmitting) ...[
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 8),
                  Text('${(progress * 100).toStringAsFixed(1)}%'),
                ] else ...[
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: _pickFile,
                        child: const Text('Select File'),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton(
                        onPressed: (_selectedFile != null && _selectedFile!.path != null) ? _submit : null,
                        child: const Text('Submit Assignment'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
