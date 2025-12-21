import 'package:yaspo_staff/model/staff/staff.dart';

abstract class StaffService{
  Future<List<Staff>> getStaff();
  Future<Staff> addStaff({required String name, required String email, required bool autoGenerate, String? password,});
  Future<void> deleteStaff({required String id});
  Future<Staff> updateStaff({
    required String id, String? name, String? email, required bool updatePermissions, List<String>? permissions,
    required bool regeneratePassword, required bool autoGenerate, String? password, required bool sendInstructions,
  });
}