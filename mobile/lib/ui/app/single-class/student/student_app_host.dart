import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/announcement/announcement_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/assignment/assignment_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/more/more_screen.dart';

class StudentAppHost extends StatefulWidget {
  const StudentAppHost({super.key, this.classId = 'single', this.className});

  final String classId;
  final String? className;

  @override
  State<StudentAppHost> createState() => _App();
}

class _App extends State<StudentAppHost> {
  int selectedIndex = 0;

  late final List<Widget> pages;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    pages = [
      AnnouncementScreen(classId: widget.classId),
      AssignmentScreen(classId: widget.classId),
      MoreScreen(classId: widget.classId),
    ];
  }

  void _onItemTapped(int index) {
    if (index == selectedIndex) return;
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.className != null
          ? AppBar(
              title: Text(widget.className!),
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
                onPressed: () => Navigator.pop(context),
              ),
            )
          : null,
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
              icon: Icon(Icons.menu_outlined),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}
