import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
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
    String name, String email,
    bool autoGenerate, String? password,
  ) async {
    Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'autogeneratePassword': autoGenerate,
    };
    if (!autoGenerate) data['password'] = password;
    try {
      var response = await authenticatedDio.put('/staff', data: data);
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
  Future<void> deleteStaff(String id) async {
    var response = await authenticatedDio.delete('/staff/$id');

    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to delete staff');
    }
  }

  @override
  Future<Staff> updateStaff(
    String id, String? name, String? email,
    bool updatePermissions, List<String>? permissions,
    bool regeneratePassword, bool autoGenerate,
    String? password, bool sendInstructions,
  ) async {
    Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;

    if (updatePermissions) data['permissions'] = permissions ?? [];

    if (regeneratePassword) {
      data['regeneratePassword'] = true;
      data['autogeneratePassword'] = autoGenerate;

      if (!autoGenerate) {
        data['password'] = password;
        data['sendInstructions'] = sendInstructions;
      }
    }

    var response = await authenticatedDio.patch('/staff/$id', data: data);
    try {
      if (response.statusCode == 200) {
        return Staff.fromJson(response.data);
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
}
