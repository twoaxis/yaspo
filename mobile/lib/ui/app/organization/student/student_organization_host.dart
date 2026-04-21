import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/class/class_cubit.dart';
import 'package:yaspo_mobile/ui/app/organization/student/classes/student_classes_view.dart';
import 'package:yaspo_mobile/ui/app/organization/student/more/student_organization_more_screen.dart';

class StudentOrganizationHost extends StatefulWidget {
  const StudentOrganizationHost({super.key});

  @override
  State<StudentOrganizationHost> createState() => _StudentOrganizationHostState();
}

class _StudentOrganizationHostState extends State<StudentOrganizationHost> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const StudentClassesView(),
    const StudentOrganizationMoreScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ClassCubit(),
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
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
            currentIndex: _selectedIndex,
            selectedItemColor: Theme.of(context).colorScheme.primary,
            unselectedItemColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
            onTap: _onItemTapped,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.laptop),
                label: 'Classes',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.menu_outlined),
                label: 'More',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
