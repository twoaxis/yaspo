import 'package:yaspo_mobile/model/staff/staff.dart';

abstract class StaffService{
  Future<List<Staff>> getStaff();
  Future<Staff> addStaff(String name,  String email,  bool autoGenerate, String? password);
  Future<void> deleteStaff(String id);
  Future<Staff> updateStaff(
     String id, String? name, String? email,  bool updatePermissions, List<String>? permissions,
     bool regeneratePassword,  bool autoGenerate, String? password,  bool sendInstructions,
  );
}