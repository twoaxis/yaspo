import 'dart:io';

void main() {
  var file = File('mobile/lib/model/quiz/quiz.dart');
  var content = file.readAsStringSync();

  content = content.replaceAll(
    "DateTime.parse(json['starts_at'])",
    "DateTime.parse(json['starts_at'].toString().endsWith('Z') ? json['starts_at'] : '\\\${json['starts_at']}Z')"
  );

  content = content.replaceAll(
    "DateTime.parse(json['start_time'])",
    "DateTime.parse(json['start_time'].toString().endsWith('Z') ? json['start_time'] : '\\\${json['start_time']}Z')"
  );

  content = content.replaceAll(
    "DateTime.parse(json['ends_at'])",
    "DateTime.parse(json['ends_at'].toString().endsWith('Z') ? json['ends_at'] : '\\\${json['ends_at']}Z')"
  );

  content = content.replaceAll(
    "DateTime.parse(json['end_time'])",
    "DateTime.parse(json['end_time'].toString().endsWith('Z') ? json['end_time'] : '\\\${json['end_time']}Z')"
  );

  file.writeAsStringSync(content);
}
