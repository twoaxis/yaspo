import 'package:flutter/services.dart';

class ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;

    if (newValue.selection.baseOffset < oldValue.selection.baseOffset) {
      return newValue;
    }

    if (text.length == 2 && oldValue.text.length == 1) {
      text += '/';
    } else if (text.length == 3 && oldValue.text.length == 2) {
      if (!text.endsWith('/')) {
        text = "${text.substring(0, 2)}/${text.substring(2)}";
      }
    }

    return newValue.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
