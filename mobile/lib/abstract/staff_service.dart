import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';

abstract class StaffService {
  Future<List<Staff>> getStaff();

  Future<Staff> addStaff(
    String name,
    String email,
    bool autoGenerate,
    String? password,
    bool? sendInstructions, {
    List<Permission>? permissions,
  });
  
  Future<List<String>> bulkImportStaff(List<Map<String, dynamic>> staffMembers);

  Future<void> deleteStaff(String id);

  Future<void> updateStaff(
    String id, {
    String? name,
    String? email,
    List<Permission>? permissions,
  });

  Future<void> resetStaffPassword(
    String id,
    bool autoGenerate,
    String? password,
    bool? sendInstructions,
  );

  Future<Staff> getStaffById(String id);

  Future<List<ClassModel>> getStaffClasses(String staffId);

  Future<void> assignClasses(String id, List<String> classIds);
}
