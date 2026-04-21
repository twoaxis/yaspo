import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/tenant_service.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/onboarding/login/login_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class DeleteOrganizationScreen extends StatefulWidget {
  const DeleteOrganizationScreen({super.key});

  @override
  State<DeleteOrganizationScreen> createState() => _DeleteOrganizationScreenState();
}

class _DeleteOrganizationScreenState extends State<DeleteOrganizationScreen> {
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
      await GetIt.I<TenantService>().deleteTenant(
        textFieldController.text.trim(),
      );

      await GetIt.I<AnalyticsService>().trackEvent(
        'delete_organization',
        parameters: {'status': 'success'},
      );

      var tokenBox = await Hive.openBox('token');
      await tokenBox.delete('access_token');
      await tokenBox.delete('refresh_token');

      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          text: "Tenant Deleted successfully",
          onComplete: (_) {},
        );
      }
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => LoginScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'delete_organization',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "Failed to delete tenant",
          onComplete: (_) {},
        );
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: fullscreenSpacing),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            icon: Icon(
                              Icons.arrow_back,
                              color: Theme.of(context).colorScheme.onSurface,
                              size: 25,
                            ),
                          ),
                          Text(
                            'Delete Organization',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 27),
                      Center(
                        child: Text(
                          'All classes, assignments, students and\nstaff accounts will be deleted.\nThis action cannot be undone.',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      SizedBox(height: 48),
                      const SizedBox(height: 5),
                      ThemedInputField(
                        labelText: "Password",
                        controller: textFieldController,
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
                PrimaryButton(
                  text: isSubmitting ? "Deleting..." : "Delete Organization",
                  onPressed: deleteTenant,
                  enabled: isButtonEnabled && !isSubmitting,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
