import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/announcements/announcements_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/assignments_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/more/more_screen.dart';
import 'package:yaspo_mobile/ui/common/meeting/active_call_bar.dart';

class StaffAppHost extends StatefulWidget {
  const StaffAppHost({super.key, this.classId = 'single', this.className});

  final String classId;
  final String? className;

  @override
  State<StaffAppHost> createState() => _App();
}

class _App extends State<StaffAppHost> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      var userCubit = context.read<UserCubit>();
      var studentCubit = context.read<StudentCubit>();
      var studentService = GetIt.I<StudentService>();

      if (userCubit.state != null) {
        try {
          var students = await studentService.getStudents();
          studentCubit.setStudents(students);
        } on DioException catch (e) {
          if (e.response?.statusCode == 400) {
            studentCubit.clearStudents();
          }
        }
      }
    });
  }

  int selectedIndex = 0;

  late final List<Widget> pages;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    pages = [
      AnnouncementScreen(classId: widget.classId),
      AssignmentsScreen(classId: widget.classId),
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
        ],
      ),
    );
  }
}

