import 'package:flutter/material.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';

class InputField extends StatefulWidget {
  const InputField({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.validator,
    this.isPasswordField = false,
    this.keyboardType = TextInputType.emailAddress,
  });
  final String labelText;
  final String hintText;
  final bool isPasswordField;
  final FormFieldValidator<String> validator;
  final TextInputType keyboardType;

  @override
  State<InputField> createState() => _InputFieldState();
}

class _InputFieldState extends State<InputField> {
  bool isVisible = false;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            widget.labelText,
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: SizedBox(
            child: TextFormField(
              validator: widget.validator,
              keyboardType: TextInputType.emailAddress,
              autovalidateMode: AutovalidateMode.always,
              cursorColor: colorScheme.surfaceContainer,
              autofocus: true,
              obscureText: widget.isPasswordField && !isVisible ? true : false,
              decoration: InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintText: widget.hintText,
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: colorScheme.surfaceContainer),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: colorScheme.primary),
                  borderRadius: BorderRadius.circular(8),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: colorScheme.primary),

                  borderRadius: BorderRadius.circular(8),
                ),

                hintStyle: TextStyle(
                  color: colorScheme.surfaceContainer.withAlpha(128),
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
                suffixIcon: widget.isPasswordField == true
                    ? GestureDetector(
                        onTap: () {
                          setState(() {
                            isVisible = !isVisible;
                          });
                        },
                        child: Icon(
                          isVisible
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
