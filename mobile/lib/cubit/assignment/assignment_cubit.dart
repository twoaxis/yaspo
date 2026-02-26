import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';

part 'assignment_state.dart';

class AssignmentCubit extends Cubit<AssignmentState> {
  final AssignmentService _assignmentService = GetIt.I<AssignmentService>();

  AssignmentCubit() : super(AssignmentInitial());

  Future<void> loadAssignments() async {
    emit(AssignmentLoading());
    try {
      var assignments = await _assignmentService.getAssignment();
      emit(AssignmentLoaded(assignments));
    } catch (e) {
      emit(AssignmentError(e.toString()));
    }
  }

  Future<void> submitAssignment(String assignmentId, String filePath, int size, String mimeType) async {
    List<Assignment> currentAssignments = [];
    if (state is AssignmentLoaded) {
      currentAssignments = (state as AssignmentLoaded).assignments;
    } else if (state is AssignmentSubmitting) {
       currentAssignments = (state as AssignmentSubmitting).assignments;
    } else if (state is AssignmentSubmissionSuccess) {
       currentAssignments = (state as AssignmentSubmissionSuccess).assignments;
    } else if (state is AssignmentSubmissionError) {
       currentAssignments = (state as AssignmentSubmissionError).assignments;
    }

    emit(AssignmentSubmitting(currentAssignments, 0.0));

    try {
      await _assignmentService.submitAssignment(
        assignmentId,
        filePath,
        size,
        mimeType,
        (sent, total) {
          var progress = sent / total;
          emit(AssignmentSubmitting(currentAssignments, progress));
        }
      );

      // Update the local list to reflect the submission status
      var updatedAssignments = currentAssignments.map((a) {
        if (a.id == assignmentId) {
          return Assignment(
            id: a.id,
            title: a.title,
            description: a.description,
            author: a.author,
            maxGrade: a.maxGrade,
            dueDate: a.dueDate,
            submitted: true,
          );
        }
        return a;
      }).toList();

      emit(AssignmentSubmissionSuccess(updatedAssignments));
      // Transition back to loaded state with the updated list so the UI reflects the change
      emit(AssignmentLoaded(updatedAssignments));
    } catch (e) {
      emit(AssignmentSubmissionError(currentAssignments, e.toString()));
    }
  }
}
