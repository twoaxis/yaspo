import 'package:flutter/material.dart';

void showLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black54,
    builder: (context) =>
        const Center(child: CircularProgressIndicator(color: Colors.white)),
  );
}

void dismissLoadingDialog(BuildContext context) {
  Navigator.of(context).pop();
}
