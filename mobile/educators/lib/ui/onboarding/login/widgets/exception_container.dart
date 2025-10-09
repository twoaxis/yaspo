import 'package:flutter/material.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';

class ExceptionContainer extends StatelessWidget {
  const ExceptionContainer({
    super.key,
    required this.showLoginException,
    required this.loginException,
  });
  final bool showLoginException;
  final String loginException;

  @override
  Widget build(BuildContext context) {
    return showLoginException
        ? Container(
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              //  color: colorScheme.primary.withValues(alpha: 0.4),
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  loginException,
                  style: TextStyle(fontSize: 16, color: colorScheme.primary),
                ),
              ),
            ),
          )
        : Container();
  }
}
