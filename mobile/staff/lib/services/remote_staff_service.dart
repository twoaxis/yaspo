import 'package:dio/dio.dart';
import 'package:yaspo_staff/abstract/staff_service.dart';
import 'package:yaspo_staff/core/authenticated_dio.dart';
import 'package:yaspo_staff/exceptions/student_exception.dart';
import 'package:yaspo_staff/model/staff/staff.dart';

class RemoteStaffService extends StaffService {
  @override
  Future<List<Staff>> getStaff() async {
    final response = await authenticatedDio.get("/staff");
    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data.map((e) => Staff.fromJson(e)).toList();
    }
    return [];
  }
  @override
  Future<Staff> addStaff({
    required String name,
    required String email,
    required bool autoGenerate,
    String? password,
  }) async {
    final Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'autogeneratePassword': autoGenerate,
    };
    if (!autoGenerate) data['password'] = password;
    try {
      final response = await authenticatedDio.put('/staff', data: data);
      if (response.statusCode == 200) {
        return Staff(id: response.data["id"], name: name);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw EmailAlreadyExist();
      }
    } catch (e) {
      rethrow;
    }
    return Staff.empty();
  }

  @override
  Future<void> deleteStaff({required String id}) async {
    final response = await authenticatedDio.delete('/staff/$id');

    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to delete staff');
    }
  }
}