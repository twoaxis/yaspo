import 'dart:io';

void main() {
  var file = File('mobile/lib/model/quiz/quiz.dart');
  var content = file.readAsStringSync();

  // Fix the syntax error in my earlier string interpolation patch
  content = content.replaceAll(
    "\\\${json['starts_at']}Z",
    "\\\${json['starts_at']}Z" // Wait, I need to look at what's in the file
  );

  file.writeAsStringSync(content);
}
