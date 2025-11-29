import 'package:dio/dio.dart';
import 'package:yaspo_staff/core/authenticated_dio.dart';
import 'package:yaspo_staff/exceptions/auth_exception.dart';

class TenantService {
  Future<void> updateTenant({required String className}) async {
    final response = await authenticatedDio.post(
      '/tenant',
      data: {"name": className},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update tenant.');
    }
  }

  Future<void> deleteTenant({required String password}) async {
    try {
      await authenticatedDio.delete('/tenant', data: {"password": password});
    } on DioException {
      throw InvalidCredentialException();
    }
  }
}
