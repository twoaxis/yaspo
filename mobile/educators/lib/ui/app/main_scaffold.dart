import 'package:flutter/material.dart';
import 'announcements.dart';

class MainScaffold extends StatefulWidget {
	const MainScaffold({super.key});

	@override
	State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
	int selectedIndex = 0;

  final List<String> pageTitles = [
		'Announcements',
		'Assignments',
		'More',
	];

	 final List<Widget> pages = [
		const AnnouncementsScreen(),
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
			appBar: AppBar(
				title: Text(pageTitles[selectedIndex]),
				actions: selectedIndex == 0
					? [
						IconButton(
							icon: const Icon(Icons.add),
							onPressed: () {},
						)
					]
					: null,
			),
			body: pages[selectedIndex],
			bottomNavigationBar: BottomNavigationBar(
  type: BottomNavigationBarType.fixed,
  backgroundColor: Colors.white,      
  currentIndex: selectedIndex,
  selectedItemColor: Colors.red,       
  unselectedItemColor: Colors.grey,    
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

