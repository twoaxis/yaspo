import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/cubit/student/student_cubit.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/students_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/student_widget.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/students/profile_student/profile_info_screen.dart';

import '../../../../../mocks/students.mocks.dart';

void main() {
  late MockStudentService mockStudentService;
  late StudentCubit studentCubit;

  Future<void> setupWidget(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<StudentCubit>(
        create: (_) => studentCubit,
        child: const MaterialApp(
          home: Scaffold(
            body: StudentsScreen(),
          ),
        ),
      ),
    );
  }

  setUp(() {
    mockStudentService = MockStudentService();
    studentCubit = StudentCubit();
    GetIt.I.reset();
  });

  testWidgets("Should show students from service", (WidgetTester tester) async {
    final students = [
      Student(id: "1", name: "Alice", email: "alice@example.com", createdAt: DateTime.now().toIso8601String()),
      Student(id: "2", name: "Bob", email: "bob@example.com", createdAt: DateTime.now().toIso8601String()),
    ];

    when(mockStudentService.getStudents()).thenAnswer((_) async => students);

    GetIt.I.registerSingleton<StudentService>(mockStudentService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(find.byType(StudentWidget), findsNWidgets(2));
    expect(find.text("Alice"), findsOneWidget);
    expect(find.text("Bob"), findsOneWidget);
  });

  testWidgets("Should show empty state message", (WidgetTester tester) async {
    when(mockStudentService.getStudents()).thenAnswer((_) async => []);

    GetIt.I.registerSingleton<StudentService>(mockStudentService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(find.text("No students available."), findsOneWidget);
  });

  testWidgets("Should show error message when service fails", (WidgetTester tester) async {
    when(mockStudentService.getStudents()).thenThrow(Exception("Failed to load"));

    GetIt.I.registerSingleton<StudentService>(mockStudentService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(find.text("Failed to load students. Please try again."), findsOneWidget);
  });

  testWidgets("Should delete student", (WidgetTester tester) async {
    final students = [
      Student(id: "1", name: "Alice", email: "alice@example.com", createdAt: DateTime.now().toIso8601String()),
    ];

    when(mockStudentService.getStudents()).thenAnswer((_) async => students);
    when(mockStudentService.deleteStudent("1")).thenAnswer((_) async {});

    GetIt.I.registerSingleton<StudentService>(mockStudentService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    // Tap on student to go to profile
    await tester.tap(find.text("Alice"));
    await tester.pumpAndSettle();

    expect(find.byType(ProfileInfoScreen), findsOneWidget);

    // Tap delete icon
    await tester.tap(find.byIcon(Icons.delete_outline_outlined));
    await tester.pumpAndSettle();

    // Confirm delete
    await tester.tap(find.text("Delete"));
    await tester.pumpAndSettle();

    verify(mockStudentService.deleteStudent("1")).called(1);
  });
}
