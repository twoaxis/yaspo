import 'package:flutter/material.dart';

class CustomContainer extends StatelessWidget {
  const CustomContainer({
    super.key,
    required this.height,
    required this.width,
    required this.child,
  });

  final double height;
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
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
