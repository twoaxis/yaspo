import 'package:dio/dio.dart';
import 'package:yaspo_staff/core/api_network.dart';
import 'package:yaspo_staff/core/api_url.dart';
import 'package:yaspo_staff/exceptions/auth_exception.dart';

class TenantService {
  final ApiClient apiClient = ApiClient();

  Future<void> updateTenant({required String className}) async {
    final response = await apiClient.sendAuthorizedRequest(
      method: "POST",
      url: '$baseUrl/tenant',
      data: {"name": className},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update tenant.');
    }
  }

  Future<void> deleteTenant({required String password}) async {
    try {
      await apiClient.sendAuthorizedRequest(
        method: "DELETE",
        url: '$baseUrl/tenant',
        data: {"password": password},
      );
    } on DioException {
      throw InvalidCredentialException();
    }
  }
}
