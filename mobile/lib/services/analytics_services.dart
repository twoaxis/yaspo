import 'dart:io';
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsServices {
  static bool get _isTest => Platform.environment.containsKey('FLUTTER_TEST');

  static FirebaseAnalytics? get analytics =>
      _isTest ? null : FirebaseAnalytics.instance;

  static Future<void> identifyUser(String uid, String type) async {
    await analytics?.setUserId(id: uid);
    await analytics?.setUserProperty(name: 'type', value: type);
  }

  static Future<void> clearUser() async {
    await analytics?.setUserId(id: null);
    await analytics?.setUserProperty(name: 'type', value: null);
  }

  static Future<void> trackLogout() async {
    await analytics?.logEvent(name: 'user_logout');
  }

  static Future<void> trackSignupSuccess(String type) async {
    await analytics?.logEvent(
      name: 'user_signup_success',
      parameters: {'type': type},
    );
  }

  static Future<void> trackSignupFailure(String error) async {
    await analytics?.logEvent(
      name: 'user_signup_error',
      parameters: {'error': error},
    );
  }

  static Future<void> trackLoginSuccess(String type) async {
    await analytics?.logEvent(
      name: 'user_login_success',
      parameters: {'type': type},
    );
  }

  static Future<void> trackLoginFailure(String error) async {
    await analytics?.logEvent(
      name: 'user_login_error',
      parameters: {'error': error},
    );
  }

  static Future<void> disabledNotifications(String type) async {
    await analytics?.logEvent(
      name: 'notifications_disabled',
      parameters: {'type': type},
    );
  }

  static Future<void> trackTenantSkip(String type) async {
    await analytics?.logEvent(
      name: 'skip_tenant_selection',
      parameters: {'type': type},
    );
  }

  static Future<void> trackTenantSelection(String tenantType) async {
    await analytics?.logEvent(
      name: 'select_tenant_type',
      parameters: {'tenant_type': tenantType},
    );
  }

  static Future<void> trackPlanSelection(String planName) async {
    await analytics?.logEvent(
      name: 'select_billing_plan',
      parameters: {'plan_name': planName},
    );
  }

  static Future<void> trackClassCreated(String className) async {
    await analytics?.logEvent(
      name: 'class_created',
      parameters: {'class_name': className},
    );
  }

  static Future<void> trackAddStudent({
    required bool autoGeneratePassword,
    required bool sendInstructions,
  }) async {
    await analytics?.logEvent(
      name: 'add_student',
      parameters: {
        'auto_generated_password': autoGeneratePassword.toString(),
        'sent_instructions': sendInstructions.toString(),
      },
    );
  }

  static Future<void> trackAddStaff({required bool isEducator}) async {
    await analytics?.logEvent(
      name: 'add_staff',
      parameters: {'is_educator': isEducator.toString()},
    );
  }

  static Future<void> trackAddAnnouncement() async {
    await analytics?.logEvent(name: 'add_announcement');
  }

  static Future<void> trackAddGradeSheet(String sheetName) async {
    await analytics?.logEvent(
      name: 'add_grade_sheet',
      parameters: {'sheet_name': sheetName},
    );
  }

  static Future<void> trackDownloadCsvSheet() async {
    await analytics?.logEvent(name: 'download_excel_sheet');
  }

  static Future<void> trackAddQuiz() async {
    await analytics?.logEvent(name: 'add_quiz');
  }

  static Future<void> trackAddAssignment() async {
    await analytics?.logEvent(name: 'add_assignment');
  }
}
