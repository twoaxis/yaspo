import 'package:flutter/material.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/grade_sheets/screen/choose_student.dart';
import 'package:yaspo_staff/ui/common/message/empty_message.dart';
import 'package:yaspo_staff/values/spaces.dart';

class GradeSheetRecord extends StatefulWidget {
  const GradeSheetRecord({super.key, required this.text});

  final String text;

  @override
  State<GradeSheetRecord> createState() => _GradeSheetRecordState();
}

class _GradeSheetRecordState extends State<GradeSheetRecord> {
  String searchQuery = '';

  final List<Map<String, dynamic>> students = [
    {'name': 'John Smith', 'score': 17, 'total': 50},
    {'name': 'Test Test Test test test', 'score': 40, 'total': 50},
    {'name': 'Sara Ali', 'score': 45, 'total': 50},
    {'name': 'Ali Mohamed', 'score': 5, 'total': 50},
    {'name': 'Nora Jhon', 'score': 41, 'total': 50},
    {'name': 'Sara Ahmed', 'score': 27, 'total': 50},
    {'name': 'Liam Scott', 'score': 17, 'total': 50},
    {'name': 'Nora Smith', 'score': 31, 'total': 50},
    {'name': 'John Jhan', 'score': 17, 'total': 50},
    {'name': 'Liam Scott', 'score': 35, 'total': 50},
  ];

  List<Map<String, dynamic>> get filteredStudents {
    return students.where((student) {
      return student['name'].toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();
  }

  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 27),
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.arrow_back,
                    color: colorScheme.onPrimary,
                    size: 25,
                  ),
                ),
                SizedBox(
                  width: 200,
                  child: Text(
                    widget.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    Icons.file_download_outlined,
                    size: 28,
                    color: colorScheme.onPrimary,
                  ),
                  onPressed: () {},
                ),
                IconButton(
                  icon: Icon(Icons.add, size: 32, color: colorScheme.onPrimary),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChooseStudentScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: searchController,
              onChanged: (value) => setState(() => searchQuery = value),
              decoration: InputDecoration(
                filled: true,
                fillColor: colorScheme.surfaceContainer.withValues(alpha: 0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                hintText: 'Search by student name',
                hintStyle: TextStyle(
                  color: colorScheme.surfaceContainer.withValues(alpha: 0.6),
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: colorScheme.surfaceContainer.withValues(alpha: 0.6),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: horizontalSpacing,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: filteredStudents.isEmpty
                  ? Center(child: EmptyMessage(text: 'No Student Found'))
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: List.generate(filteredStudents.length, (
                          index,
                        ) {
                          final student = filteredStudents[index];
                          return Row(
                            children: [
                              Text(
                                student['name'],
                                style: TextStyle(
                                  fontSize: 16,
                                  color: colorScheme.onPrimary,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${student['score']}/${student['total']}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: colorScheme.onPrimary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              IconButton(
                                onPressed: () {},
                                icon: Icon(
                                  Icons.more_vert,
                                  color: colorScheme.onPrimary,
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
