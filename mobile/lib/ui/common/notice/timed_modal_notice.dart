import 'package:flutter/material.dart';

Future<void> showTimedModalNotice({
  required BuildContext context,
  required Duration duration,
  required IconData icon,
  required Color iconColor,
  required String text,
  required void Function(bool dismissedManually) onComplete,
}) async {
  bool dismissedManually = true;

  await showModalBottomSheet(
    context: context,
    isDismissible: true,
    enableDrag: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    builder: (modalContext) {
      return _TimedModalNotice(
        duration: duration,
        icon: icon,
        iconColor: iconColor,
        text: text,
        onComplete: () {
          dismissedManually = false;
          if (modalContext.mounted) {
            Navigator.of(modalContext).pop();
          }
        },
      );
    },
  ).whenComplete(() {
    onComplete(dismissedManually);
  });
}

class _TimedModalNotice extends StatefulWidget {
  final Duration duration;
  final IconData icon;
  final Color iconColor;
  final String text;
  final VoidCallback onComplete;

  const _TimedModalNotice({
    required this.duration,
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.onComplete,
  });

  @override
  State<_TimedModalNotice> createState() => _TimedModalNoticeState();
}

class _TimedModalNoticeState extends State<_TimedModalNotice>
    with TickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          widget.onComplete();
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 320),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 120,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (_, _) {
                    return LinearProgressIndicator(
                      value: _controller.value,
                      minHeight: 8,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),
              Icon(widget.icon, size: 120, color: widget.iconColor),
              const SizedBox(height: 20),
              Text(
                widget.text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
