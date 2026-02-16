import 'package:yaspo_mobile/model/staff/staff.dart';

abstract class StaffService {
  Future<List<Staff>> getStaff();

  Future<Staff> addStaff(
    String name, String email,
    bool autoGenerate, String? password, bool? sendInstructions, {
    List<String>? permissions,
  });

  Future<void> deleteStaff(String id);

  Future<void> updateStaff(
    String id, {
    String? name, String? email,
    bool updatePermissions = false, List<String>? permissions,
    bool changePassword = false, bool autoGeneratePassword = true,
    String? password, bool sendInstructions = false,
  });
}
