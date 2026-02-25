part of 'assignment_cubit.dart';

abstract class AssignmentState {}

class AssignmentInitial extends AssignmentState {}

class AssignmentLoading extends AssignmentState {}

class AssignmentLoaded extends AssignmentState {
  final List<Assignment> assignments;
  AssignmentLoaded(this.assignments);
}

class AssignmentError extends AssignmentState {
  final String message;
  AssignmentError(this.message);
}

class AssignmentSubmitting extends AssignmentState {
  final List<Assignment> assignments;
  final double progress;
  AssignmentSubmitting(this.assignments, this.progress);
}

class AssignmentSubmissionSuccess extends AssignmentState {
  final List<Assignment> assignments;
  AssignmentSubmissionSuccess(this.assignments);
}

class AssignmentSubmissionError extends AssignmentState {
  final List<Assignment> assignments;
  final String message;
  AssignmentSubmissionError(this.assignments, this.message);
}
