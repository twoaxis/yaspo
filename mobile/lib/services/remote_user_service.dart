import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/user_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/staff_exception.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/user/user.dart';

class RemoteUserService extends UserService {
  @override
  Future<void> updateSelfProfile(String name) async {
    Map<String, dynamic> data = {'name': name};
    try {
      var response = await authenticatedDio.post('/users/me', data: data);
      if (response.statusCode == 200) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        throw Exception('Missing permission to update profile');
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<User> getUserById(String id) async {
    try {
      var response = await authenticatedDio.get('/users/$id');
      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw UserNotFoundException();
      }
    } catch (e) {
      rethrow;
    }
    throw Exception('Failed to fetch user');
  }

  @override
  Future<List<ClassModel>> getMyClasses() async {
    try {
      var response = await authenticatedDio.get('/users/me/classes');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        return data.map((e) => ClassModel.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw UserNotFoundException();
      }
    } catch (e) {
      rethrow;
    }
    throw Exception('Failed to fetch my classes');
  }
}
