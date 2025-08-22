import 'package:flutter/material.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/announcements/screen/announcements.dart';
import 'package:yaspo_educators/ui/app/more/screen/more_screen.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _App();
}

class _App extends State<App> {
  int selectedIndex = 0;

  final List<String> pageTitles = ['Announcements', 'Assignments', 'Math 2025'];

  final List<Widget> pages = [
    const AnnouncementScreen(),
    const Center(child: Text('Assignments')),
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
      appBar: AppBar(
        title: Text(
          pageTitles[selectedIndex],
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: selectedIndex == 2
                ? colorScheme.primary
                : colorScheme.onPrimary,
          ),
        ),
        actions: selectedIndex == 0
            ? [
                IconButton(
                  icon: Icon(Icons.add, size: 32, color: colorScheme.onPrimary),
                  onPressed: () {},
                ),
              ]
            : null,
      ),
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: Container(
        height: 120,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colorScheme.outline, width: 1)),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: selectedIndex,
          selectedItemColor: colorScheme.primary,
          unselectedItemColor: colorScheme.outline,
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
