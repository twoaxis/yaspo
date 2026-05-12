import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/exceptions/staff_exception.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';

class RemoteStaffService extends StaffService {
  @override
  Future<List<Staff>> getStaff() async {
    var response = await authenticatedDio.get("/staff");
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
    List<Permission>? permissions,
  }) async {
    Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'autogenerate_password': autoGenerate,
    };

    if (permissions != null) {
      data['permissions'] = permissions.map((e) => e.name).toList();
    }

    if (!autoGenerate) {
      data['password'] = password;
      data['send_instructions'] = sendInstructions;
    }
    try {
      var response = await authenticatedDio.put('/staff', data: data);
      if (response.statusCode == 200) {
        return Staff(
          id: response.data['id'],
          name: name,
          email: email,
          permissions: permissions ?? [],
          createdAt: DateTime.now().toString(),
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
  Future<List<String>> bulkImportStaff(
      List<Map<String, dynamic>> staffMembers) async {
    try {
      var response =
          await authenticatedDio.post('/staff/bulk', data: staffMembers);
      if (response.statusCode == 200) {
        return List<String>.from(response.data['ids']);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw EmailAlreadyExist();
      }
    } catch (e) {
      rethrow;
    }
    return [];
  }

  @override
  Future<void> deleteStaff(String id) async {
    var response = await authenticatedDio.delete('/staff/$id');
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
  }) async {
    Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    if (permissions != null) {
      data['permissions'] = permissions.map((e) => e.name).toList();
    }

    try {
      var response = await authenticatedDio.patch('/staff/$id', data: data);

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
    bool? sendInstructions,
  ) async {
    Map<String, dynamic> data = {'autogenerate_password': autoGenerate};
    if (!autoGenerate) {
      data['password'] = password;
      data['send_instructions'] = sendInstructions;
    }
    var response = await authenticatedDio.post(
      '/staff/$id/password',
      data: data,
    );
    if (response.statusCode == 200) {
      return;
    } else {
      throw Exception('Failed to reset password');
    }
  }

  @override
  Future<Staff> getStaffById(String id) async {
    try {
      var response = await authenticatedDio.get("/staff/$id");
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

  @override
  Future<List<ClassModel>> getStaffClasses(String staffId) async {
    var response = await authenticatedDio.get('/staff/$staffId/classes');
    if (response.statusCode == 200) {
      List<dynamic> data = response.data;
      return data.map((e) => ClassModel.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<void> assignClasses(String id, List<String> classIds) async {
    try {
      var response = await authenticatedDio.post(
        '/staff/$id/classes',
        data: {'classIds': classIds},
      );
      if (response.statusCode == 200) {
        return;
      }
    } catch (e) {
      rethrow;
    }
    throw Exception('Failed to assign classes to staff');
  }
}
