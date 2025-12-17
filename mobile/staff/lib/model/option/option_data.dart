import 'package:flutter/material.dart';

class OptionData {
  final Key key;
  final String label;
  final IconData icon;
  final Future<void> Function() onTap;

  final String? confirmTitle;
  final String? confirmMessage;
  final String? confirmActionText;

  const OptionData({
    required this.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.confirmTitle,
    this.confirmMessage,
    this.confirmActionText,
  });
}
