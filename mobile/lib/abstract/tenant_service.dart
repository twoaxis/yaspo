abstract class TenantService {
  Future<void> createTenant(String name, String plan, Map<String, dynamic> payment);
  Future<void> createOrganization(String name, String plan, Map<String, dynamic> payment);
  Future<void> updateTenant(String className);
  Future<void> deleteTenant(String password);
  Future<Map<String, dynamic>> getBillingInfo();
  Future<void> updateCard(Map<String, dynamic> payment);
  Future<void> cancelSubscription();
  Future<void> changePlan(String plan);
}
