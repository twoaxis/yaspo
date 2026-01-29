import 'package:flutter/material.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/assignment_widget.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/create_assignment_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  List<Map<String, dynamic>> assignments = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Assignments ',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Spacer(),
                  IconButton(
                    onPressed: () async {
                      var result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CreateAssignmentScreen(),
                        ),
                      );

                      if (result != null) {
                        setState(() {
                          assignments.add(result);
                        });
                      }
                    },
                    icon: Icon(
                      Icons.add,
                      size: 32,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),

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
