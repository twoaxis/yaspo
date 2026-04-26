import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/tenant_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/model/tenant/tenant.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/organization_settings/delete_organization_screen.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class OrganizationInfoScreen extends StatefulWidget {
  const OrganizationInfoScreen({super.key});

  @override
  State<OrganizationInfoScreen> createState() => _OrganizationInfoScreenState();
}

class _OrganizationInfoScreenState extends State<OrganizationInfoScreen> {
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
      await GetIt.I<TenantService>().updateTenant(
        textFieldController.text.trim(),
      );

      await GetIt.I<AnalyticsService>().trackEvent(
        'update_organization',
        parameters: {'status': 'success'},
      );

      if (mounted) {
        var userCubit = context.read<UserCubit>();
        var currentUser = userCubit.state;

        var updatedUser = User(
          tenant: Tenant(
            id: currentUser!.tenant!.id,
            name: textFieldController.text.trim(),
            type: currentUser.tenant!.type,
          ),
          name: currentUser.name,
          email: currentUser.email,
          type: currentUser.type,
          id: currentUser.id,
          permissions: currentUser.permissions,
        );

        userCubit.setUserModel(updatedUser);

        showTimedModalNotice(
          context: context,
          duration: Duration(seconds: 3),
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          text: "Updated organization name successfully",
          onComplete: (_) {},
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'update_organization',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "An error has occurred",
          onComplete: (_) {},
        );
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  void initState() {
    textFieldController.addListener(checkInput);
    var user = context.read<UserCubit>().state;
    var tenantName = user?.tenant?.name ?? '';
    textFieldController.text = tenantName;
    super.initState();
  }

  @override
  void dispose() {
    textFieldController.dispose();
    super.dispose();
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
                            'Organization Info',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 27),
                      BlocBuilder<UserCubit, User?>(
                        builder: (context, state) {
                          return ThemedInputField(
                            controller: textFieldController,
                            textInputAction: TextInputAction.next,
                            labelText: "Name",
                            hintText: 'Organization Name',
                            validator: (input) {
                              if (input == null || input.isEmpty) {
                                  return 'Organization name is required.';
                              }
                              return null;
                            },
                          );
                        },
                      ),
                      SizedBox(height: 59),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => DeleteOrganizationScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'Delete organization permanently.',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PrimaryButton(
                  text: isSubmitting ? "Saving..." : "Save Changes",
                  onPressed: updateTenant,
                  enabled: isButtonEnabled && !isSubmitting,
                ),
                SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

