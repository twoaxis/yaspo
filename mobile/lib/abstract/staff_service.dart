import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';

abstract class StaffService {
  Future<List<Staff>> getStaff([String classId = 'single']);

  Future<Staff> addStaff(
    String name,
    String email,
    bool autoGenerate,
    String? password,
    bool? sendInstructions, {
    String classId = 'single',
    List<Permission>? permissions,
    List<String>? assignedClassIds,
  });

  Future<void> deleteStaff(String id, [String classId = 'single']);

  Future<void> updateStaff(
    String id, {
    String? name,
    String? email,
    List<Permission>? permissions,
    List<String>? assignedClassIds,
    String classId = 'single',
  });

  Future<void> resetStaffPassword(
    String id,
    bool autoGenerate,
    String? password,
    bool? sendInstructions, [
    String classId = 'single',
  ]);

  Future<Staff> getStaffById(String id, [String classId = 'single']);
}
