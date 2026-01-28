import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';

class RemoteAssignmentService extends AssignmentService {

  @override
  Future<List<Assignment>> getAssignment() async {
    var response = await authenticatedDio.get("/assignments");
    if (response.statusCode == 200) {
      List<dynamic> data = response.data;
      return data.map((e) => Assignment.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<Assignment> addAssignment(String title, String description, int maxGrade, String dueDate) {
    // TODO: implement addAssignment
    throw UnimplementedError();
  }

  @override
  Future deleteAssignment(String assignmentId) async {
    var response = await authenticatedDio.delete("/assignments/$assignmentId");

    if (response.statusCode != 204) {
      throw Exception('Failed to delete assignment');
    }
  }
}