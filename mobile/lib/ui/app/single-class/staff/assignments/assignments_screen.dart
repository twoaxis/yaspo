import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/assignment_header.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/assignment_widget.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  List<Map<String, dynamic>> assignments = [];

  void _createAssignment(Map<String, dynamic> assignment) {
    setState(() {
      assignments.insert(0, assignment);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              AssignmentHeader(createAssignment: _createAssignment,),
              Expanded(
                child: assignments.isEmpty
                    ? Center(
                        child: Text(
                          'No assignments yet. Create one!',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: assignments.length,
                        itemBuilder: (context, index) {
                          var assignment = assignments[index];
                          return AssignmentWidget(
                            title: assignment['title']!,
                            dueDate: assignment['dueDate']!,
                            isCompleted: assignment['isCompleted'] ?? false,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
