import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/util/validators.dart';

class UpdateInfoForm extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final bool nameSubmitted;
  final bool emailSubmitted;

  const UpdateInfoForm({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.nameSubmitted,
    required this.emailSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ThemedInputField(
          controller: nameController,
          labelText: "Name",
          hintText: "Ahmed Helmy",
          textInputAction: TextInputAction.next,
          validator: (input) => validateName(input, isSubmitted: nameSubmitted),
        ),
        const SizedBox(height: 31),
        ThemedInputField(
          controller: emailController,
          labelText: "Email",
          hintText: "ahmedhelmy@twoaxis.org",
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          validator: (input) => validateEmail(input, isSubmitted: emailSubmitted),
        ),
      ],
    );
  }
}
