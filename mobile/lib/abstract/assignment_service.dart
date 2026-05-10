import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/model/assignment/assignment_submission.dart';

abstract class AssignmentService {
  Future<List<Assignment>> getAssignment([String classId = 'single']);
  Future<Assignment> addAssignment(
    String title,
    String description,
    int maxGrade,
    String dueDate,
    String author, [
    String classId = 'single',
  ]);
  Future deleteAssignment(String assignmentId, [String classId = 'single']);
  Future<void> updateAssignment(
    String assignmentId,
    String title,
    String description,
    int maxGrade,
    String dueDate, [
    String classId = 'single',
  ]);
  Future<void> submitAssignment(
    String assignmentId,
    String filePath,
    int size,
    String mimeType,
    void Function(int, int) onProgress, [
    String classId = 'single',
  ]);
  Future<List<AssignmentSubmission>> getAssignmentSubmissions(
    String assignmentId, [
    String classId = 'single',
  ]);
}
