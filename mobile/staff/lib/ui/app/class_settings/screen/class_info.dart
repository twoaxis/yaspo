import 'package:flutter/material.dart';
import 'package:yaspo_staff/services/tenant_service.dart';
import 'package:yaspo_staff/theme/color_scheme.dart';
import 'package:yaspo_staff/ui/app/class_settings/screen/delete_class.dart';
import 'package:yaspo_staff/ui/app/student/widget/custom_text_field.dart';
import 'package:yaspo_staff/ui/common/input/primary_button.dart';
import 'package:yaspo_staff/ui/onboarding/login/widgets/exception_container.dart';
import 'package:yaspo_staff/values/spaces.dart';

class ClassInfo extends StatefulWidget {
  const ClassInfo({super.key});

  @override
  State<ClassInfo> createState() => _ClassInfoState();
}

class _ClassInfoState extends State<ClassInfo> {
  GlobalKey<FormState> formKey = GlobalKey();
  TextEditingController textFieldController = TextEditingController();

  bool isButtonEnabled = false;
  bool isSubmitting = false;

  void checkInput() {
    setState(() {
      isButtonEnabled = textFieldController.text.trim().isNotEmpty;
    });
  }

  Future<void> updateTenant() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      await TenantService().updateTenant(
        className: textFieldController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Updated tenant successfully'),
            backgroundColor: colorScheme.primaryContainer,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sorry, failed to update tenant'),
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
  void initState() {
    textFieldController.addListener(checkInput);
    super.initState();
  }

  @override
  void dispose() {
    textFieldController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var errorException;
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
                    'Class Info',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 27),
              CustomTextField(
                labelText: "Name:",
                controller: textFieldController,
                obscureText: false,
                textInputAction: TextInputAction.next,
                hintText: 'Math 2025',
                validator: (input) {
                  if (input == null || input.isEmpty) {
                    return 'Class name is required.';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              errorException != null
                  ? ExceptionContainer(loginException: errorException!)
                  : Container(),
              SizedBox(height: 39),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => DeleteClass()),
                    );
                  },
                  child: Text(
                    'Delete class permanently.',
                    style: TextStyle(color: colorScheme.primary, fontSize: 15),
                  ),
                ),
              ),
              Spacer(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: PrimaryButton(
        isButtonEnabled: isButtonEnabled,
        isSubmitting: isSubmitting,
        text: 'Save Changes',
        onPressed: () {
          updateTenant();
        },
      ),
    );
  }
}
