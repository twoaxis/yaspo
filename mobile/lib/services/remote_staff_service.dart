import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/exceptions/staff_exception.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';

class RemoteStaffService extends StaffService {
  @override
  Future<List<Staff>> getStaff([String classId = 'single']) async {
    var response = await authenticatedDio.get("/classes/$classId/staff");
    if (response.statusCode == 200) {
      List<dynamic> data = response.data;
      return data.map((e) => Staff.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<Staff> addStaff(
    String name,
    String email,
    bool autoGenerate,
    String? password,
    bool? sendInstructions, {
    String classId = 'single',
    List<Permission>? permissions,
    List<String>? assignedClassIds,
  }) async {
    Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'autogenerate_password': autoGenerate,
    };

    if (permissions != null) {
      data['permissions'] = permissions.map((e) => e.name).toList();
    }
    if (assignedClassIds != null) {
      data['assigned_classes'] = assignedClassIds;
    }

    if (!autoGenerate) {
      data['password'] = password;
      data['send_instructions'] = sendInstructions;
    }
    try {
      var response = await authenticatedDio.put('/classes/$classId/staff', data: data);
      if (response.statusCode == 200) {
        return Staff(
          id: response.data['id'],
          name: name,
          email: email,
          permissions: permissions ?? [],
          createdAt: DateTime.now().toString(),
          assignedClassIds: assignedClassIds ?? [],
        );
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
  Future<void> deleteStaff(String id, [String classId = 'single']) async {
    var response = await authenticatedDio.delete('/classes/$classId/staff/$id');
    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to delete staff');
    }
  }

  @override
  Future<void> updateStaff(
    String id, {
    String? name,
    String? email,
    List<Permission>? permissions,
    List<String>? assignedClassIds,
    String classId = 'single',
  }) async {
    Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    if (permissions != null) {
      data['permissions'] = permissions.map((e) => e.name).toList();
    }
    if (assignedClassIds != null) {
      data['assigned_classes'] = assignedClassIds;
    }

    try {
      var response = await authenticatedDio.patch('/classes/$classId/staff/$id', data: data);

      if (response.statusCode == 200) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw EmailAlreadyExist();
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> resetStaffPassword(
    String id,
    bool autoGenerate,
    String? password,
    bool? sendInstructions, [
    String classId = 'single',
  ]) async {
    Map<String, dynamic> data = {'autogenerate_password': autoGenerate};
    if (!autoGenerate) {
      data['password'] = password;
      data['send_instructions'] = sendInstructions;
    }
    var response = await authenticatedDio.post(
      '/classes/$classId/staff/$id/password',
      data: data,
    );
    if (response.statusCode == 200) {
      return;
    } else {
      throw Exception('Failed to reset password');
    }
  }

  @override
  Future<Staff> getStaffById(String id, [String classId = 'single']) async {
    try {
      var response = await authenticatedDio.get("/classes/$classId/staff/$id");
      if (response.statusCode == 200) {
        return Staff.fromJson(response.data);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw UserNotFoundException();
      }
    } catch (e) {
      rethrow;
    }
    return Staff.empty();
  }
}
