import 'package:yaspo_mobile/abstract/tenant_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';

class RemoteTenantService extends TenantService {
  @override
  Future<void> createTenant(String name, String plan, Map<String, dynamic> payment) async {
    var response = await authenticatedDio.put(
      '/tenant/single',
      data: {"name": name, "plan": plan, "payment": payment},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add tenant.');
    }
  }

  @override
  Future<void> createOrganization(String name, String plan, Map<String, dynamic> payment) async {
    var response = await authenticatedDio.put(
      '/tenant/organization',
      data: {"name": name, "plan": plan, "payment": payment},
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

  @override
  Future<Map<String, dynamic>> getBillingInfo() async {
    var response = await authenticatedDio.get('/tenant/billing');
    if (response.statusCode != 200) {
      throw Exception('Failed to get billing info.');
    }
    return response.data as Map<String, dynamic>;
  }

  @override
  Future<void> updateCard(Map<String, dynamic> payment) async {
    var response = await authenticatedDio.post('/tenant/billing/card', data: payment);
    if (response.statusCode != 200) {
      throw Exception('Failed to update card.');
    }
  }

  @override
  Future<void> cancelSubscription() async {
    var response = await authenticatedDio.post('/tenant/billing/cancel');
    if (response.statusCode != 200) {
      throw Exception('Failed to cancel subscription.');
    }
  }

  @override
  Future<void> changePlan(String plan) async {
    var response = await authenticatedDio.post('/tenant/billing/plan', data: {"plan": plan});
    if (response.statusCode != 200) {
      throw Exception('Failed to change plan.');
    }
  }
}
