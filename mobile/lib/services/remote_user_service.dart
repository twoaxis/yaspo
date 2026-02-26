import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/user_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';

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
}
