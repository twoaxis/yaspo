import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:yaspo_staff/exceptions/auth_exception.dart';
import 'package:yaspo_staff/services/tenant_service.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/student/widget/custom_text_field.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/ui/onboarding/login/screen/login_page.dart';
import 'package:yaspo_staff/values/spaces.dart';

class DeleteClass extends StatefulWidget {
  const DeleteClass({super.key});

  @override
  State<DeleteClass> createState() => _DeleteClassState();
}

class _DeleteClassState extends State<DeleteClass> {
  TextEditingController textFieldController = TextEditingController();

  GlobalKey<FormState> formKey = GlobalKey();
  bool isButtonEnabled = false;
  bool isSubmitting = false;

  void checkInput() {
    setState(() {
      isButtonEnabled = textFieldController.text.trim().isNotEmpty;
    });
  }

  @override
  void initState() {
    textFieldController.addListener(checkInput);
    super.initState();
  }

  @override
  void dispose() {
    textFieldController.dispose();
    super.dispose();
  }

  Future<void> deleteTenant() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      await TenantService().deleteTenant(
        password: textFieldController.text.trim(),
      );

      final tokenBox = await Hive.openBox('token');
      await tokenBox.delete('access_token');
      await tokenBox.delete('refresh_token');

      SnackBar(
        content: Text('Successfully Deleted Tenant'),
        backgroundColor: colorScheme.primaryContainer,
        behavior: SnackBarBehavior.floating,
      );

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => LoginPage()),
          (Route<dynamic> route) => false,
        );
      }
    } on InvalidCredentialException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invalid Password.'),
            backgroundColor: colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete tenant.'),
            backgroundColor: colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 27),
              Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      Icons.arrow_back,
                      color: colorScheme.onPrimary,
                      size: 25,
                    ),
                  ),
                  Text(
                    'Delete Class',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 27),
              Center(
                child: Text(
                  'All assignments, quizzes, grade sheets and\naccounts will be deleted.\nThis action cannot be undone. ',
                  style: TextStyle(color: colorScheme.onPrimary, fontSize: 18),
                ),
              ),
              SizedBox(height: 48),
              CustomTextField(
                labelText: "Password:",
                controller: textFieldController,
                obscureText: true,
                textInputAction: TextInputAction.next,
                hintText: '••••••••••',
                validator: (input) {
                  if (input == null || input.isEmpty) {
                    return 'Password is required.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: PrimaryButton(
        isButtonEnabled: isButtonEnabled,
        isSubmitting: isSubmitting,
        text: 'Delete Class',
        onPressed: () {
          deleteTenant();
        },
      ),
    );
  }
}
