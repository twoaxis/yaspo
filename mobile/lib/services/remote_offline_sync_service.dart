import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/model/offline_sync/offline_sync_request.dart';

class RemoteOfflineSyncService implements OfflineSyncService {
  final String boxName = 'offline_sync_requests';
  bool _isSyncing = false;
  final _syncEventController = StreamController<void>.broadcast();

  @override
  Stream<void> get onSyncComplete => _syncEventController.stream;

  @override
  Future<void> enqueueRequest(OfflineSyncRequest request) async {
    var box = await Hive.openBox(boxName);
    await box.add(request.toJson());
    _attemptSync();
  }

  Future<void> _attemptSync() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      var box = await Hive.openBox(boxName);
      if (box.isEmpty) return;

      List<int> keysToRemove = [];
      for (var key in box.keys) {
        var reqJson = box.get(key);
        if (reqJson == null) continue;
        var req = OfflineSyncRequest.fromJson(
          Map<String, dynamic>.from(reqJson),
        );

        try {
          Response response;
          var options = Options(extra: {'offline_retry': true});

          if (req.method == 'PUT') {
            response = await authenticatedDio.put(
              req.url,
              data: req.data,
              options: options,
            );
          } else if (req.method == 'POST') {
            response = await authenticatedDio.post(
              req.url,
              data: req.data,
              options: options,
            );
          } else if (req.method == 'PATCH') {
            response = await authenticatedDio.patch(
              req.url,
              data: req.data,
              options: options,
            );
          } else if (req.method == 'DELETE') {
            response = await authenticatedDio.delete(req.url, options: options);
          } else {
            keysToRemove.add(key);
            continue;
          }

          if (response.statusCode == 201 ||
              response.statusCode == 200 ||
              response.statusCode == 204) {
            keysToRemove.add(key);
            await _reconcileCache(req, response.data);
          }
        } on DioException catch (e) {
          if (e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.error is SocketException) {
            break;
          } else {
            keysToRemove.add(key);
            await _revertCache(req);
          }
        } catch (e) {
          keysToRemove.add(key);
          await _revertCache(req);
        }
      }

      for (var key in keysToRemove) {
        await box.delete(key);
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _reconcileCache(
    OfflineSyncRequest req,
    dynamic responseData,
  ) async {
    LocalCacheBaseService cache = GetIt.I<LocalCacheBaseService>();
    String cacheKey = '';

    if (req.entityType == 'announcement') {
      cacheKey = 'announcements_${req.classId}';
    } else if (req.entityType == 'assignment') {
      cacheKey = 'assignments_${req.classId}';
    } else if (req.entityType == 'quiz') {
      cacheKey = 'quizzes_${req.classId}';
    } else if (req.entityType == 'class') {
      cacheKey = 'classes';
    } else if (req.entityType == 'grade_sheet') {
      cacheKey = 'grade_sheets_${req.classId}';
    } else if (req.entityType == 'staff') {
      cacheKey = 'staff';
    } else if (req.entityType == 'student') {
      cacheKey = 'students';
    }

    if (cacheKey.isNotEmpty) {
      var cachedData = await cache.getCachedData(cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        if (req.method != 'DELETE') {
          var index = list.indexWhere((e) => e['id']?.toString() == req.tempId);
          if (index != -1) {
            if (responseData != null &&
                responseData is Map &&
                responseData['id'] != null) {
              list[index]['id'] = responseData['id'];
            }
            list[index]['isPending'] = false;
            await cache.cacheData(cacheKey, list);
          }
        }
        _syncEventController.add(null);
      }
    }
  }

  Future<void> _revertCache(OfflineSyncRequest req) async {
    LocalCacheBaseService cache = GetIt.I<LocalCacheBaseService>();
    String cacheKey = '';

    if (req.entityType == 'announcement') {
      cacheKey = 'announcements_${req.classId}';
    } else if (req.entityType == 'assignment') {
      cacheKey = 'assignments_${req.classId}';
    } else if (req.entityType == 'quiz') {
      cacheKey = 'quizzes_${req.classId}';
    } else if (req.entityType == 'class') {
      cacheKey = 'classes';
    } else if (req.entityType == 'grade_sheet') {
      cacheKey = 'grade_sheets_${req.classId}';
    } else if (req.entityType == 'staff') {
      cacheKey = 'staff';
    } else if (req.entityType == 'student') {
      cacheKey = 'students';
    }

    if (cacheKey.isNotEmpty && req.method != 'DELETE') {
      var cachedData = await cache.getCachedData(cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id']?.toString() == req.tempId);
        await cache.cacheData(cacheKey, list);
        _syncEventController.add(null);
      }
    }
  }

  @override
  void onInternetConnected() {
    _attemptSync();
  }
}
