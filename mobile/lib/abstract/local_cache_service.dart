abstract class LocalCacheBaseService {
  Future<void> cacheData(String boxName, dynamic data);
  Future<dynamic> getCachedData(String boxName);
  Future<void> clearCache(String boxName);
}
