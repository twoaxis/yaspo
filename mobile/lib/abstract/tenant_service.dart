abstract class TenantService {
  Future<void> createTenant(String name, String plan);
  Future<void> createOrganization(String name, String plan);
  Future<void> updateTenant(String className);
  Future<void> deleteTenant(String password);
}
