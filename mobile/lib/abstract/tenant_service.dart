abstract class TenantService {
  Future<void> updateTenant({required String className});
  Future<void> deleteTenant({required String password});
}
