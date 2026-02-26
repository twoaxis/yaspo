import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/announcement/announcement_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/assignment/assignment_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/more/more_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/quiz/student_quiz_list_screen.dart';

class StudentAppHost extends StatefulWidget {
  const StudentAppHost({super.key});

  @override
  State<StudentAppHost> createState() => _App();
}

class _App extends State<StudentAppHost> {
  int selectedIndex = 0;

  final List<Widget> pages = [
    const AnnouncementScreen(),
    const AssignmentScreen(),
    const StudentQuizListScreen(),
    const MoreScreen(),
  ];

  void _onItemTapped(int index) {
    if (index == selectedIndex) return;
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: Container(
        height: 120,
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outline,
              width: 2,
            ),
          ),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: selectedIndex,
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.4),
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              label: 'Announcements',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.check_box_outlined),
              label: 'Assignments',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.quiz_outlined),
              label: 'Quizzes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_outlined),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}
