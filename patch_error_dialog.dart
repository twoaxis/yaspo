import 'dart:io';

void main() {
  var file = File('mobile/lib/ui/app/single-class/student/quiz/quiz_session_screen.dart');
  var content = file.readAsStringSync();

  content = content.replaceAll(
    "void _showErrorDialog(String message) {",
    "void _showErrorDialog(String message, {bool forceExit = false}) {"
  );

  content = content.replaceAll(
    '''        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],''',
    '''        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (forceExit) Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],'''
  );

  file.writeAsStringSync(content);
}
