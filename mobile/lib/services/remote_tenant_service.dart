import 'package:yaspo_staff/abstract/tenant_service.dart';
import 'package:yaspo_staff/core/authenticated_dio.dart';

class RemoteTenantService extends TenantService {
  @override
  Future<void> updateTenant(String className) async {
    final response = await authenticatedDio.post(
      '/tenant',
      data: {"name": className},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update tenant.');
    }
  }

  @override
  Future<void> deleteTenant(String password) async {
    final response = await authenticatedDio.delete(
      '/tenant',
      data: {"password": password},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete tenant.');
    }
  }
}
