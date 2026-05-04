import 'dart:io';

void main() {
  var file = File('mobile/lib/ui/app/single-class/student/quiz/quiz_session_screen.dart');
  var content = file.readAsStringSync();

  content = content.replaceAll(
    '''      if (mounted) {
        _sessionCubit.setSubmitting(false);
        var forceExit = e.toString().contains('403');
        _showErrorDialog(\'\'\'Failed to submit quiz.
\$e\'\'\', forceExit: forceExit);
      }''',
    '''      if (mounted) {
        _sessionCubit.setSubmitting(false);
        var is403 = e.toString().contains('403');
        var message = is403
            ? 'Time is up! Your quiz session has ended.'
            : 'Failed to submit quiz.\\n\$e';
        _showErrorDialog(message, forceExit: is403);
      }'''
  );

  file.writeAsStringSync(content);
}
