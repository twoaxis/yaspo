import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet_record.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';

class RemoteGradeSheetService extends GradeSheetService {
  final ConnectivityBaseService _connectivity =
      GetIt.I<ConnectivityBaseService>();
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();
  final String _cacheKey = 'grade_sheets';

  @override
  Future<List<GradeSheet>> getGradeSheets([String classId = 'single']) async {
    var response = await authenticatedDio.get("/classes/$classId/grade-sheets");
    if (response.statusCode == 200) {
      return (response.data as List)
          .map((e) => GradeSheet.fromJson(e))
          .toList();
  Future<List<GradeSheet>> getGradeSheets() async {
    try {
      var response = await authenticatedDio.get("/grade-sheets");
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(_cacheKey, data);
        return data.map((e) => GradeSheet.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => GradeSheet.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<GradeSheet> addGradeSheet(
    String name,
    bool visible, [
    String classId = 'single',
  ]) async {
  Future<GradeSheet> addGradeSheet(String name, bool visible) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

    var data = {"name": name, "visible": visible};

    var response = await authenticatedDio.put(
      "/classes/$classId/grade-sheets",
      data: data,
    );
    var response = await authenticatedDio.put("/grade-sheets", data: data);

    if (response.statusCode == 201) {
      var newGradeSheet = GradeSheet(
        id: response.data["id"],
        name: name,
        visible: visible,
      );

      // Update Cache
      var cachedData = await _cache.getCachedData(_cacheKey);
      List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
      list.add(newGradeSheet.toJson());
      await _cache.cacheData(_cacheKey, list);

      return newGradeSheet;
    } else {
      throw Exception('Failed to add grade sheet');
    }
  }

  @override
  Future<void> deleteGradeSheet(
    String gradeSheetId, [
    String classId = 'single',
  ]) async {
  Future<void> deleteGradeSheet(String gradeSheetId) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

    try {
      var response = await authenticatedDio.delete(
        "/classes/$classId/grade-sheets/$gradeSheetId",
      );
      if (response.statusCode == 204) {
        // Update Cache
        var cachedData = await _cache.getCachedData(_cacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          list.removeWhere((e) => e['id'] == gradeSheetId);
          await _cache.cacheData(_cacheKey, list);
        }
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
  }

  @override
  Future<void> updateGradeSheetVisibility(
    String gradeSheetId,
    bool visible, [
    String classId = 'single',
  ]) async {
    bool visible,
  ) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

    try {
      var response = await authenticatedDio.post(
        "/grade-sheets/$gradeSheetId/visible",
        data: {"visible": visible},
      );
      if (response.statusCode == 200) {
        // Update Cache
        var cachedData = await _cache.getCachedData(_cacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          int index = list.indexWhere((e) => e['id'] == gradeSheetId);
          if (index != -1) {
            var item = Map<String, dynamic>.from(list[index]);
            item['visible'] = visible;
            list[index] = item;
            await _cache.cacheData(_cacheKey, list);
          }
        }
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
  }

  // grade Sheet Records
  @override
  Future<List<GradeSheetRecord>> getRecords(
    String gradeSheetId, [
    String classId = 'single',
  ]) async {
  Future<List<GradeSheetRecord>> getRecords(String gradeSheetId) async {
    String recordsCacheKey = '${_cacheKey}_${gradeSheetId}_records';
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/grade-sheets/$gradeSheetId',
      );
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(recordsCacheKey, data);
        return data.map((e) => GradeSheetRecord.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(recordsCacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => GradeSheetRecord.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
    return [];
  }

  @override
  Future<GradeSheetRecord> addStudentRecord(
    String studentId,
    String gradeSheetId,
    String grade,
  ) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

    String grade, [
    String classId = 'single',
  ]) async {
    var data = {"student_id": studentId, "grade": grade};
    try {
      var response = await authenticatedDio.put(
        '/classes/$classId/grade-sheets/$gradeSheetId/records',
        data: data,
      );
      if (response.statusCode == 201) {
        var newRecord = GradeSheetRecord(
          id: response.data["id"],
          studentId: studentId,
          grade: grade,
        );

        // Update Cache
        String recordsCacheKey = '${_cacheKey}_${gradeSheetId}_records';
        var cachedData = await _cache.getCachedData(recordsCacheKey);
        List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
        list.add(newRecord.toJson());
        await _cache.cacheData(recordsCacheKey, list);

        return newRecord;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
    return GradeSheetRecord.empty();
  }

  @override
  Future<List<String>> bulkImportRecords(
    String gradeSheetId,
    List<Map<String, dynamic>> recordsList, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.post(
        '/classes/$classId/grade-sheets/$gradeSheetId/records/bulk',
        data: recordsList,
      );

      if (response.statusCode == 201) {
        return (response.data["ids"] as List)
            .map((id) => id.toString())
            .toList();
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else if (e.response?.statusCode == 400) {
        rethrow;
      } else {
        rethrow;
      }
    }
    return [];
  }

  @override
  Future<void> deleteStudentRecord(
    String gradeSheetId,
    String studentRecordId,
  ) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

  Future<void> deleteStudentRecord(
    String gradeSheetId,
    String studentRecordId, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.delete(
        '/classes/$classId/grade-sheets/$gradeSheetId/records/$studentRecordId',
      );
      if (response.statusCode == 204) {
        // Update Cache
        String recordsCacheKey = '${_cacheKey}_${gradeSheetId}_records';
        var cachedData = await _cache.getCachedData(recordsCacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          list.removeWhere((e) => e['id'] == studentRecordId);
          await _cache.cacheData(recordsCacheKey, list);
        }
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
  }

  @override
  Future<void> updateStudentRecord(
    String studentRecordId,
    String gradeSheetId,
    String grade,
  ) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

    String grade, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.patch(
        '/classes/$classId/grade-sheets/$gradeSheetId/records/$studentRecordId',
        data: {"grade": grade},
      );
      if (response.statusCode == 200) {
        // Update Cache
        String recordsCacheKey = '${_cacheKey}_${gradeSheetId}_records';
        var cachedData = await _cache.getCachedData(recordsCacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          int index = list.indexWhere((e) => e['id'] == studentRecordId);
          if (index != -1) {
            var item = Map<String, dynamic>.from(list[index]);
            item['grade'] = grade;
            list[index] = item;
            await _cache.cacheData(recordsCacheKey, list);
          }
        }
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
  }
}
