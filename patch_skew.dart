import 'dart:io';

void main() {
  var file = File('mobile/lib/ui/app/single-class/student/quiz/quiz_session_screen.dart');
  var content = file.readAsStringSync();

  content = content.replaceAll(
    '''      if (mounted) {
        setState(() {
          _sessionCubit = QuizSessionCubit(quizData);
          _endTime = quizData.endsAt!;
          _timeLeft = _endTime.difference(DateTime.now().toUtc());
          _initialized = true;
          _loading = false;
        });
        _startTimer();
      }''',
    '''      if (mounted) {
        setState(() {
          _sessionCubit = QuizSessionCubit(quizData);
          var serverStartTime = quizData.startsAt!;
          var serverEndTime = quizData.endsAt!;
          var localNow = DateTime.now().toUtc();
          var clockSkew = serverStartTime.difference(localNow);
          _endTime = serverEndTime.subtract(clockSkew);
          _timeLeft = _endTime.difference(DateTime.now().toUtc());
          _initialized = true;
          _loading = false;
        });
        _startTimer();
      }'''
  );

  file.writeAsStringSync(content);
}
