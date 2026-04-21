import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/abstract/tenant_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/exceptions/auth_exception.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/staff_organization_host.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff_app_host.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/onboarding/notification/notification_screen.dart';
import 'package:yaspo_mobile/util/token_util.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class TenantClassNameScreen extends StatefulWidget {
  const TenantClassNameScreen({
    super.key,
    required this.tenantPlan,
    this.isOrganization = false,
  });

  final String tenantPlan;
  final bool isOrganization;

  @override
  State<TenantClassNameScreen> createState() => _TenantClassNameScreenState();
}

class _TenantClassNameScreenState extends State<TenantClassNameScreen> {
  final TextEditingController classNameController = TextEditingController();
  bool isButtonEnabled = false;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    classNameController.addListener(_checkInput);
  }

  void _checkInput() {
    setState(() {
      isButtonEnabled = classNameController.text.trim().isNotEmpty;
    });
  }

  @override
  void dispose() {
    classNameController.dispose();
    super.dispose();
  }

  void createTenant() async {
    if (!isButtonEnabled || isSubmitting) return;
    setState(() => isSubmitting = true);
    try {
      await GetIt.I<AnalyticsService>().trackEvent(
        'create_class',
        parameters: {
          'status': 'success',
          'class_name': classNameController.text.trim(),
        },
      );
      if (widget.isOrganization) {
        await GetIt.I<TenantService>().createOrganization(
          classNameController.text.trim(),
          widget.tenantPlan,
        );
      } else {
        await GetIt.I<TenantService>().createTenant(
          classNameController.text.trim(),
          widget.tenantPlan,
        );
      }

      refreshUserToken();

      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: Duration(seconds: 3),
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          text: "Add Tenant successfully",
          onComplete: (_) async {
            bool hasPermission = await GetIt.I<NotificationService>()
                .hasPermission();
            if (!hasPermission && mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => NotificationScreen()),
                (route) => false,
              );
            } else {
              if (mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      if (widget.isOrganization) {
                        return const StaffOrganizationHost();
                      }
                      return const StaffAppHost();
                    },
                  ),
                  (route) => false,
                );
              }
            }
          },
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'create_class',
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

  Future<void> refreshUserToken() async {
    var refreshToken = await GetIt.I<TokenStorageService>().getRefreshToken();
    if (refreshToken == null) return;

    try {
      var response = await GetIt.I<AuthService>().refresh(refreshToken);

      await GetIt.I<TokenStorageService>().setTokens(
        response.accessToken,
        response.refreshToken,
      );

      if (mounted) {
        context.read<UserCubit>().setUserModel(
          TokenUtil.decodeToken(response.accessToken),
        );
      }
    } on InvalidCredentialException {
      await GetIt.I<TokenStorageService>().clearTokens();

      if (mounted) context.read<UserCubit>().setUserModel(null);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(fullscreenSpacing),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_outlined, size: 25),
                    ),
                  ),
                  Text(
                    widget.isOrganization ? "Organization name" : "Class name",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),
              ThemedInputField(
                controller: classNameController,
                labelText: widget.isOrganization
                    ? "Organization Name"
                    : "Class Name",
                hintText: widget.isOrganization
                    ? "My Organization"
                    : "Math 2025",
                textInputAction: TextInputAction.done,
              ),

              const Spacer(),
              PrimaryButton(
                text: isSubmitting ? "Submitting..." : "Submit",
                onPressed: createTenant,
                enabled: isButtonEnabled && !isSubmitting,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
