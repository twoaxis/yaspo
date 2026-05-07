import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/abstract/user_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/staff_exception.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/user/user.dart';

class RemoteUserService extends UserService {
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();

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
    String cacheKey = 'user_$id';
    try {
      var response = await authenticatedDio.get('/users/$id');
      if (response.statusCode == 200) {
        await _cache.cacheData(cacheKey, response.data);
        return User.fromJson(response.data);
      }
    } on DioException catch (e) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return User.fromJson(Map<String, dynamic>.from(cachedData));
      }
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
    String cacheKey = 'my_classes';
    try {
      var response = await authenticatedDio.get('/users/me/classes');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(cacheKey, data);
        return data.map((e) => ClassModel.fromJson(e)).toList();
      }
    } on DioException catch (e) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => ClassModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      if (e.response?.statusCode == 404) {
        throw UserNotFoundException();
      }
    } catch (e) {
      rethrow;
    }
    throw Exception('Failed to fetch my classes');
  }
}
