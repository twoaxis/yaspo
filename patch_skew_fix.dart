import 'dart:io';

void main() {
  var file = File('mobile/lib/ui/app/single-class/student/quiz/quiz_session_screen.dart');
  var content = file.readAsStringSync();

  content = content.replaceAll(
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
      }''',
    '''      if (mounted) {
        setState(() {
          _sessionCubit = QuizSessionCubit(quizData);
          _endTime = quizData.endsAt!;
          _timeLeft = _endTime.difference(DateTime.now().toUtc());
          _initialized = true;
          _loading = false;
        });
        _startTimer();
      }'''
  );

  // Actually, wait. In _formatDuration, the timer logic uses difference(), which is truncated in Dart.
  // The backend sets `EndTime = StartTime.AddMinutes(TimeLimitInMinutes)`.
  // If the timer starts tracking, _timeLeft will be something like 9 minutes and 59 seconds for a 10 min quiz.
  // In _formatDuration: `d.inMinutes` will be 9, `d.inSeconds` will be 59.
  // Wait, if it's a 9 minute quiz, and TimeLimitInMinutes=9.
  // Then EndTime - StartTime = 9:00 exactly.
  // If we calculate difference(now) right after StartQuiz returns, `now` will be after `StartTime` because of network latency.
  // So EndTime - now = e.g. 8 minutes 59 seconds.
  // In `_formatDuration`, `d.inMinutes` = 8, `d.inSeconds % 60` = 59. It displays 08:59!
  // It DOES NOT display 10.
  // Why did the user say "i made the quiz 9 minutes it shows 10 on mobile"?
  // If it shows 10, then _timeLeft is between 10:00 and 10:59!
  // This means `EndTime` from backend is MORE than 9 minutes into the future from `localNow`!
  // Wait, if localNow is behind the server, e.g. server is 1 minute AHEAD.
  // Server StartTime = 10:01. Server EndTime = 10:10 (9 mins).
  // Device receives this. localNow = 10:00.
  // _timeLeft = EndTime.difference(localNow) = 10:10 - 10:00 = 10 minutes!!
  // EXACTLY. The clock skew is REAL, but my implementation of `clockSkew` was wrong because I used `startsAt` from the quiz model instead of `startTime` of the session!
  file.writeAsStringSync(content);
}
