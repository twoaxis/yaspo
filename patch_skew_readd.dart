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
          // start_time maps to startsAt in Quiz.fromJson
          var sessionStartTime = quizData.startsAt;
          var sessionEndTime = quizData.endsAt!;

          if (sessionStartTime != null) {
            var localNow = DateTime.now().toUtc();
            var clockSkew = sessionStartTime.difference(localNow);
            _endTime = sessionEndTime.subtract(clockSkew);
          } else {
            _endTime = sessionEndTime;
          }

          _timeLeft = _endTime.difference(DateTime.now().toUtc());
          _initialized = true;
          _loading = false;
        });
        _startTimer();
      }'''
  );

  file.writeAsStringSync(content);
}
