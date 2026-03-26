import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/tenant/tenant.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/quizzes_screen.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/quizzes/quiz_widget.dart';

import '../../../../../mocks/analytics.mocks.dart';
import '../../../../../mocks/quiz.mocks.dart';

void main() {
  late MockQuizService mockQuizService;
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
        child: const MaterialApp(home: Scaffold(body: QuizzesScreen())),
      ),
    );
  }

  setUp(() {
    mockQuizService = MockQuizService();
    mockAnalyticsService = MockAnalyticsService();
    GetIt.I.reset();
  });

  testWidgets("Should show quizzes from service", (WidgetTester tester) async {
    var quizzes = [
      Quiz(
        id: "1",
        title: "Midterm Quiz",
        totalPoints: 10,
        isPublished: false,
        questionsCount: 5,
        timeLimitInMinutes: 30,
      ),
      Quiz(
        id: "2",
        title: "Final Quiz",
        totalPoints: 20,
        isPublished: true,
        questionsCount: 10,
        timeLimitInMinutes: 60,
      ),
    ];

    when(mockQuizService.getQuizzes()).thenAnswer((_) async => quizzes);

    GetIt.I.registerSingleton<QuizService>(mockQuizService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(find.byType(QuizWidget), findsNWidgets(2));
    expect(find.text("Midterm Quiz"), findsOneWidget);
    expect(find.text("Final Quiz"), findsOneWidget);
  });

  testWidgets("Should show empty state message", (WidgetTester tester) async {
    when(mockQuizService.getQuizzes()).thenAnswer((_) async => []);

    GetIt.I.registerSingleton<QuizService>(mockQuizService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(find.text("No quizzes yet. Create one!"), findsOneWidget);
  });

  testWidgets("Should show error message when service fails", (
    WidgetTester tester,
  ) async {
    when(mockQuizService.getQuizzes()).thenThrow(Exception("Failed to load"));

    GetIt.I.registerSingleton<QuizService>(mockQuizService);
    GetIt.I.registerSingleton<AnalyticsService>(mockAnalyticsService);

    await setupWidget(tester);
    await tester.pumpAndSettle();

    expect(
      find.text("Failed to load quizzes.\nPlease try again later."),
      findsOneWidget,
    );
  });
}
