import 'package:hive_flutter/hive_flutter.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';

class LocalCacheService extends LocalCacheBaseService {
  @override
  Future<void> cacheData(String boxName, dynamic data) async {
    var box = await Hive.openBox(boxName);
    await box.put('data', data);
  }

  @override
  Future<dynamic> getCachedData(String boxName) async {
    var box = await Hive.openBox(boxName);
    return box.get('data');
  }

  @override
  Future<void> clearCache(String boxName) async {
    var box = await Hive.openBox(boxName);
    await box.delete('data');
  }
}
