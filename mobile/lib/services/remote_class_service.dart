import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';

class RemoteClassService extends ClassService {
  @override
  Future<List<ClassModel>> getClasses() async {
    var response = await authenticatedDio.get('/classes');
    if (response.statusCode == 200) {
      List<dynamic> data = response.data;
      return data.map((e) => ClassModel.fromJson(e)).toList();
    }
    throw Exception('Failed to fetch classes');
  }

  @override
  Future<List<ClassModel>> getMyClasses() async {
    var response = await authenticatedDio.get('/users/me/classes');
    if (response.statusCode == 200) {
      List<dynamic> data = response.data;
      return data.map((e) => ClassModel.fromJson(e)).toList();
    }
    throw Exception('Failed to fetch my classes');
  }

  @override
  Future<void> createClass(String name) async {
    var response = await authenticatedDio.post(
      '/classes',
      data: {'name': name},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to create class');
    }
  }

  @override
  Future<void> deleteClass(String id) async {
    var response = await authenticatedDio.delete('/classes/$id');
    if (response.statusCode != 200) {
      throw Exception('Failed to delete class');
    }
  }

  @override
  Future<void> updateClass(String id, String name) async {
    var response = await authenticatedDio.put(
      '/classes/$id',
      data: {'name': name},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update class');
    }
  }
}
