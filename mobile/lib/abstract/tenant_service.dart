abstract class TenantService {
  Future<void> updateTenant(String className);

  Future<void> deleteTenant(String password);
}
