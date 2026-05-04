import 'dart:io';

void main() {
  var file = File('mobile/lib/model/quiz/quiz.dart');
  var content = file.readAsStringSync();

  // Fix the syntax error in my earlier string interpolation patch
  content = content.replaceAll(
    "'\\\${json['starts_at']}Z'",
    "\"\${json['starts_at']}Z\""
  );

  content = content.replaceAll(
    "'\\\${json['start_time']}Z'",
    "\"\${json['start_time']}Z\""
  );

  content = content.replaceAll(
    "'\\\${json['ends_at']}Z'",
    "\"\${json['ends_at']}Z\""
  );

  content = content.replaceAll(
    "'\\\${json['end_time']}Z'",
    "\"\${json['end_time']}Z\""
  );

  file.writeAsStringSync(content);
}
