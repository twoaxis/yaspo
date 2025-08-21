import 'package:flutter/material.dart';

class LoginTextFormField extends StatefulWidget {
  const LoginTextFormField({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.isPasswordField,
  });
  final String labelText;
  final String hintText;
  final bool isPasswordField;

  @override
  State<LoginTextFormField> createState() => _LoginTextFormFieldState();
}

class _LoginTextFormFieldState extends State<LoginTextFormField> {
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
              fontFamily: 'Sen',
              color: Color(0xFFA72222),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: SizedBox(
            height: 50,
            child: TextFormField(
              cursorColor: Color(0xFF414141),
              autofocus: true,
              obscureText: widget.isPasswordField && !isVisible ? true : false,
              decoration: InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintText: widget.hintText,
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF414141)),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFA72222)),
                  borderRadius: BorderRadius.circular(8),
                ),
                hintStyle: TextStyle(
                  fontFamily: 'Sen',
                  color: Color(0x45000000),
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
