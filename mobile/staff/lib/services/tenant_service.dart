import 'package:yaspo_staff/core/api_network.dart';
import 'package:yaspo_staff/core/api_url.dart';

class TenantService {
  final ApiClient apiClient = ApiClient();

  Future<void> updateTenant({required String className}) async {
    final response = await apiClient.sendAuthorizedRequest(
      method: "POST",
      url: '$baseUrl/tenant',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update tenant.');
    }
  }

  Future<void> deleteTenant({required String password}) async {
    final response = await apiClient.sendAuthorizedRequest(
      method: "DELETE",
      url: '$baseUrl/tenant',
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete tenant.');
    }
  }
}
