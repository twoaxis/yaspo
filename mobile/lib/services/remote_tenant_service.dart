import 'package:yaspo_mobile/abstract/tenant_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';

class RemoteTenantService extends TenantService {
  @override
  Future<void> createTenant(String name, String plan) async {
    var response = await authenticatedDio.put(
      '/tenant/single',
      data: {"name": name, "plan": plan},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add tenant.');
    }
  }

  @override
  Future<void> createOrganization(String name, String plan) async {
    var response = await authenticatedDio.put(
      '/tenant/organization',
      data: {"name": name, "plan": plan},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to create organization.');
    }
  }

  @override
  Future<void> updateTenant(String className) async {
    var response = await authenticatedDio.post(
      '/tenant',
      data: {"name": className},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update tenant.');
    }
  }

  @override
  Future<void> deleteTenant(String password) async {
    var response = await authenticatedDio.delete(
      '/tenant',
      data: {"password": password},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete tenant.');
    }
  }
}
