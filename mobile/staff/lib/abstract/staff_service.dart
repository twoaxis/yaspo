import 'package:yaspo_staff/model/staff/staff.dart';

abstract class StaffService{
  Future<List<Staff>> getStaff();
  Future<Staff> addStaff({required String name, required String email, required bool autoGenerate, String? password,});
  Future<void> deleteStaff({required String id});
}