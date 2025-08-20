import 'package:flutter/material.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/screens/announcement/announcements.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _App();
}

class _App extends State<App> {
  int selectedIndex = 0;

  final List<String> pageTitles = ['Announcements', 'Assignments', 'More'];

  final List<Widget> pages = [
    const AnnouncementScreen(),
    const Center(child: Text('Assignments')),
    const Center(child: Text('More')),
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
      backgroundColor: colorScheme.background,
      appBar: AppBar(
        title: Text(pageTitles[selectedIndex]),
        actions: selectedIndex == 0
            ? [IconButton(icon: const Icon(Icons.add), onPressed: () {})]
            : null,
      ),
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: colorScheme.background,
        currentIndex: selectedIndex,
        selectedItemColor: colorScheme.primary,
        unselectedItemColor: colorScheme.surface,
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
    );
  }
}
