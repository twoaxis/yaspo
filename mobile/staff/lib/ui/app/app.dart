import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/student_services.dart';
import 'package:yaspo_staff/cubit/student/student_cubit.dart';
import 'package:yaspo_staff/cubit/user/user_cubit.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/announcements/screen/announcements.dart';
import 'package:yaspo_staff/ui/app/more/screen/more_screen.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _App();
}

class _App extends State<App> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userCubit = context.read<UserCubit>();
      final studentCubit = context.read<StudentCubit>();
      final studentService = GetIt.I<StudentService>();

      if (userCubit.state != null) {
        try {
          final students = await studentService.getStudents();
          studentCubit.setStudents(students);
          log(students.toString());
        } on DioException catch (e) {
          if (e.response?.statusCode == 400) {
            studentCubit.clearStudents();
          }
        }
      }
    });
  }

  int selectedIndex = 0;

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
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: Container(
        height: 120,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colorScheme.outline, width: 2)),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: selectedIndex,
          selectedItemColor: colorScheme.primary,
          unselectedItemColor: colorScheme.onPrimary.withValues(alpha: 0.4),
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
