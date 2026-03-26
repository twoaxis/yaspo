import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/model/tenant/tenant.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/assignments_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/assignments/assignment_widget.dart';

import '../../../../../mocks/analytics.mocks.dart';
import '../../../../../mocks/assignment.mocks.dart';

void main() {
  late MockAssignmentService mockAssignmentService;
  late MockAnalyticsService mockAnalyticsService;

  Future<void> setupWidget(WidgetTester tester) async {
    var userCubit = UserCubit();
    userCubit.setUserModel(
      User(
        id: "userId",
        name: "Teacher",
        email: "teacher@example.com",
        tenant: Tenant(
          id: "tenantId",
          name: "Tenant",
          type: TenantType.SINGLE_CLASS,
        ),
        type: UserType.STAFF,
        permissions: [Permission.EDUCATOR],
      ),
    );

    await tester.pumpWidget(
      BlocProvider<UserCubit>(
        create: (_) => userCubit,
        child: const MaterialApp(home: Scaffold(body: AssignmentsScreen())),
      ),
    );
  }

  setUp(() {
    mockAssignmentService = MockAssignmentService();
    mockAnalyticsService = MockAnalyticsService();
    GetIt.I.reset();
  });

  testWidgets("Should show assignments from service", (
    WidgetTester tester,
  ) async {
    var assignments = [
      Assignment(
        id: "1",
        title: "Math Homework",
        description: "Solve problems 1-10",
        author: "Teacher",
        maxGrade: 100,
        dueDate: DateTime.now().add(const Duration(days: 1)).toIso8601String(),
      ),
      Assignment(
        id: "2",
        title: "Science Project",
        description: "Build a volcano",
        author: "Teacher",
        maxGrade: 100,
        dueDate: DateTime.now().add(const Duration(days: 2)).toIso8601String(),
      ),
    ];

    when(
      mockAssignmentService.getAssignment(),
    ).thenAnswer((_) async => assignments);

    GetIt.I.registerSingleton<AssignmentService>(mockAssignmentService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(find.byType(AssignmentWidget), findsNWidgets(2));
    expect(find.text("Math Homework"), findsOneWidget);
    expect(find.text("Science Project"), findsOneWidget);
  });

  testWidgets("Should show empty state message", (WidgetTester tester) async {
    when(mockAssignmentService.getAssignment()).thenAnswer((_) async => []);

    GetIt.I.registerSingleton<AssignmentService>(mockAssignmentService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(find.text("No assignments yet. Create one!"), findsOneWidget);
  });

  testWidgets("Should show error message when service fails", (
    WidgetTester tester,
  ) async {
    when(
      mockAssignmentService.getAssignment(),
    ).thenThrow(Exception("Failed to load"));

    GetIt.I.registerSingleton<AssignmentService>(mockAssignmentService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(
      find.text("Failed to load assignments.\nPlease try again later."),
      findsOneWidget,
    );
  });

  testWidgets("Should delete assignment", (WidgetTester tester) async {
    var assignment = Assignment(
      id: "1",
      title: "Math Homework",
      description: "Solve problems 1-10",
      author: "Teacher",
      maxGrade: 100,
      dueDate: DateTime.now().add(const Duration(days: 1)).toIso8601String(),
    );

    when(
      mockAssignmentService.getAssignment(),
    ).thenAnswer((_) async => [assignment]);
    when(mockAssignmentService.deleteAssignment("1")).thenAnswer((_) async {});

    GetIt.I.registerSingleton<AssignmentService>(mockAssignmentService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    // Open options
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    // Tap delete
    await tester.tap(find.text('Delete Assignment'));
    await tester.pumpAndSettle();

    // Tap confirm delete
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    verify(mockAssignmentService.deleteAssignment("1")).called(1);
    expect(find.byType(AssignmentWidget), findsNothing);
  });
}
