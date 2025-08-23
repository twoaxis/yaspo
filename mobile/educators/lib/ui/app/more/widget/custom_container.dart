import 'package:flutter/material.dart';

class CustomContainer extends StatelessWidget {
  const CustomContainer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 358,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.onSecondary,
            width: 1,
          ),
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.onSecondary,
            width: 1,
          ),
          right: BorderSide(
            color: Theme.of(context).colorScheme.onSecondary,
            width: 1,
          ),
          left: BorderSide(
            color: Theme.of(context).colorScheme.onSecondary,
            width: 1,
          ),
        ),
      ),
      child: child,
    );
  }
}
