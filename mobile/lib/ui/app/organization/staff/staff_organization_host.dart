import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/cubit/class/class_cubit.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/classes/staff_classes_view.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/more/staff_organization_more_screen.dart';
import 'package:yaspo_mobile/ui/common/meeting/active_call_bar.dart';

class StaffOrganizationHost extends StatefulWidget {
  const StaffOrganizationHost({super.key});

  @override
  State<StaffOrganizationHost> createState() => _StaffOrganizationHostState();
}

class _StaffOrganizationHostState extends State<StaffOrganizationHost> {
  int selectedIndex = 0;

  final List<Widget> pages = [
    const StaffClassesView(),
    const StaffOrganizationMoreScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ClassCubit(),
      child: Scaffold(
        body: IndexedStack(index: selectedIndex, children: pages),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ActiveCallBar(),
            Container(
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
          ],
        ),
      ),
    );
  }
}
