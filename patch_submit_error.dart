import 'dart:io';

void main() {
  var file = File('mobile/lib/ui/app/single-class/student/quiz/quiz_session_screen.dart');
  var content = file.readAsStringSync();

  content = content.replaceAll(
    '''      if (mounted) {
        _sessionCubit.setSubmitting(false);
        _showErrorDialog(\'\'\'Failed to submit quiz. Please try again.
\$e\'\'\');
      }''',
    '''      if (mounted) {
        _sessionCubit.setSubmitting(false);
        var forceExit = e.toString().contains('403');
        _showErrorDialog(\'\'\'Failed to submit quiz.
\$e\'\'\', forceExit: forceExit);
      }'''
  );

  content = content.replaceAll(
    '''      if (mounted) {
        setState(() => _loading = false);
        _showErrorDialog(\'\'\'Failed to start quiz session.
\$e\'\'\');
      }''',
    '''      if (mounted) {
        setState(() => _loading = false);
        _showErrorDialog(\'\'\'Failed to start quiz session.
\$e\'\'\', forceExit: true);
      }'''
  );

  file.writeAsStringSync(content);
}
