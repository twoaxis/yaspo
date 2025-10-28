import 'package:dio/dio.dart';
import 'package:yaspo_educators/core/api_url.dart';
import 'package:yaspo_educators/exceptions/tenant_exceptions.dart';

class TenantService {
  Future<void> updateTenant({required String className}) async {
    try {
      await Dio().post('$baseUrl/tenant', data: {'name': className});
    } on DioException catch (e) {
      if (e.response!.statusCode == 403) {
        throw MissingPermissionException();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTenant({required String password}) async {
    try {
      await Dio().delete('$baseUrl/tenant', data: {'password': password});
    } on DioException catch (e) {
      if (e.response!.statusCode == 401) {
        throw MissingAuthException();
      }
    } catch (e) {
      rethrow;
    }
  }
}
