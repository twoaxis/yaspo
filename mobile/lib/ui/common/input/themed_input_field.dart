import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ThemedInputField extends StatefulWidget {
  const ThemedInputField({
    super.key,
    required this.labelText,
    this.hintText = "",
    required this.controller,
    this.validator,
    this.obscureText = false,
    this.toggleVisibilityButton = false,
    this.primaryColored = false,
    this.keyboardType = TextInputType.emailAddress,
    this.textInputAction = TextInputAction.next,
    this.testKey = "",
    this.readonly,
    this.ontap,
    this.suffixIcon,
    this.focusNode,
    this.onFieldSubmitted,
    this.autofillHints,
    this.inputFormatters,
  });

  final String labelText;
  final String hintText;
  final bool obscureText;
  final bool toggleVisibilityButton;
  final FormFieldValidator<String>? validator;
  final TextInputType keyboardType;
  final TextEditingController controller;
  final TextInputAction textInputAction;
  final bool primaryColored;
  final String testKey;
  final bool? readonly;
  final VoidCallback? ontap;
  final IconData? suffixIcon;
  final FocusNode? focusNode;
  final ValueChanged<String>? onFieldSubmitted;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<ThemedInputField> createState() => _ThemedInputFieldState();
}

class _ThemedInputFieldState extends State<ThemedInputField> {
  bool isVisible = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 385,
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "${widget.labelText}:",
              style: TextStyle(
                color: widget.primaryColored
                    ? Theme.of(context).colorScheme.primary
                    : Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: TextFormField(
              autofillHints: widget.autofillHints,
              focusNode: widget.focusNode,
              onFieldSubmitted: widget.onFieldSubmitted,
              readOnly: widget.readonly ?? false,
              onTap: widget.ontap,
              onTapUpOutside: (event) => FocusScope.of(context).unfocus(),
              maxLines: widget.keyboardType == TextInputType.multiline ? 5 : 1,
              controller: widget.controller,
              validator: widget.validator,
              key: Key(widget.testKey),
              keyboardType: widget.keyboardType,
              autovalidateMode: AutovalidateMode.disabled,
              cursorColor: Theme.of(context).colorScheme.outline,
              textInputAction: widget.textInputAction,
              inputFormatters: widget.inputFormatters,
              autofocus: true,
              obscureText: widget.obscureText && !isVisible,
              decoration: InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintText: widget.hintText,
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                hintStyle: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
                suffixIcon: widget.obscureText && widget.toggleVisibilityButton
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
                    : widget.suffixIcon != null
                    ? Icon(widget.suffixIcon)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
