import 'dart:async';
import 'package:flutter/material.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';

class QuizCard extends StatefulWidget {
  final Quiz quiz;
  final VoidCallback onTap;

  const QuizCard({super.key, required this.quiz, required this.onTap});

  @override
  State<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends State<QuizCard> {
  Timer? _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _now = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _isStarted =>
      widget.quiz.startsAt == null || _now.isAfter(widget.quiz.startsAt!);
  bool get _isEnded =>
      widget.quiz.endsAt != null && _now.isAfter(widget.quiz.endsAt!);
  bool get _canTake =>
      _isStarted && !_isEnded && !(widget.quiz.hasTaken ?? false);

  String _getStatusText() {
    if (widget.quiz.hasTaken ?? false) {
      return 'Completed';
    }

    if (_isEnded) {
      return 'Missed';
    }

    if (!_isStarted) {
      var diff = widget.quiz.startsAt!.difference(_now);
      if (diff.inDays > 0) {
        return 'Starts in ${diff.inDays} ${diff.inDays == 1 ? 'day' : 'days'}';
      }
      if (diff.inHours > 0) {
        return 'Starts in ${diff.inHours} ${diff.inHours == 1 ? 'hour' : 'hours'}';
      }
      if (diff.inMinutes > 0) {
        return 'Starts in ${diff.inMinutes} ${diff.inMinutes == 1 ? 'minute' : 'minutes'}';
      }
      return 'Starting soon...';
    }

    var diff = widget.quiz.endsAt!.difference(_now);
    if (diff.inDays > 0) {
      return 'Ends in ${diff.inDays} ${diff.inDays == 1 ? 'day' : 'days'}';
    }
    if (diff.inHours > 0) {
      return 'Ends in ${diff.inHours} ${diff.inHours == 1 ? 'hour' : 'hours'}';
    }
    return 'Ends in ${diff.inMinutes} ${diff.inMinutes == 1 ? 'minute' : 'minutes'}';
  }

  Color _getStatusColor(BuildContext context) {
    if (widget.quiz.hasTaken ?? false) {
      return Colors.green;
    }
    if (_isEnded) {
      return Theme.of(context).colorScheme.error;
    }
    if (!_isStarted) {
      return Colors.orange;
    }
    return Theme.of(context).colorScheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    var statusText = _getStatusText();
    var statusColor = _getStatusColor(context);

    return InkWell(
      onTap: _canTake || (widget.quiz.hasTaken ?? false) ? widget.onTap : null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
          color: _canTake || (widget.quiz.hasTaken ?? false)
              ? null
              : Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.quiz.title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                if (widget.quiz.hasTaken ?? false)
                  const Icon(Icons.check_circle, color: Colors.green)
                else if (_canTake)
                  Icon(
                    Icons.play_circle_outline,
                    color: Theme.of(context).colorScheme.primary,
                  )
                else if (!_isStarted)
                  const Icon(Icons.timer_outlined, color: Colors.orange)
                else
                  Icon(
                    Icons.lock_outline,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: statusColor),
                const SizedBox(width: 4),
                Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
                const Spacer(),
                Text(
                  '${widget.quiz.questionsCount ?? 0} Questions',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
