import 'package:yaspo_mobile/model/assignment/assignment.dart';

abstract class AssignmentService{
  Future<List<Assignment>> getAssignment();
  Future<Assignment> addAssignment(String title, String description, int maxGrade, String dueDate, String author);
  Future deleteAssignment(String assignmentId);
  Future<void> updateAssignment(String assignmentId, String title, String description, int maxGrade, String dueDate);
  Future<void> submitAssignment(String assignmentId, String filePath, int size, String mimeType, void Function(int, int) onProgress);
}
