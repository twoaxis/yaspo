import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/abstract/credential_manager_service.dart';
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/enums/tenant_type.dart';
import 'package:yaspo_mobile/enums/user_type.dart';
import 'package:yaspo_mobile/exceptions/auth_exception.dart';
import 'package:yaspo_mobile/ui/app/organization/staff/staff_organization_host.dart';
import 'package:yaspo_mobile/ui/app/organization/student/student_organization_host.dart';
import 'package:yaspo_mobile/ui/app/single-class/staff/staff_app_host.dart';
import 'package:yaspo_mobile/ui/app/single-class/student/student_app_host.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/input/themed_input_field.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/ui/onboarding/forget_password/forget_password_screen.dart';
import 'package:yaspo_mobile/ui/onboarding/notification/notification_screen.dart';
import 'package:yaspo_mobile/ui/onboarding/tenant/tenant_screen.dart';
import 'package:yaspo_mobile/util/token_util.dart';
import 'package:yaspo_mobile/util/validators.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> formKey = GlobalKey();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode emailFocusNode = FocusNode();

  bool emailSubmitted = false;
  bool passwordSubmitted = false;
  bool loading = false;

  String? _lastFetchedEmail;
  String? _lastFetchedPassword;

  Future<void> login() async {
    setState(() {
      emailSubmitted = true;
      passwordSubmitted = true;
    });
    if (!formKey.currentState!.validate()) return;
    setState(() {
      loading = true;
    });

    try {
      String? fcmToken = await GetIt.I<NotificationService>().getFcmToken();
      var response = await GetIt.I<AuthService>().login(
        emailController.text.trim(),
        passwordController.text.trim(),
        fcmToken!,
      );

      var userData = TokenUtil.decodeToken(response.accessToken);

      await GetIt.I<TokenStorageService>().setTokens(
        response.accessToken,
        response.refreshToken,
      );

      if (emailController.text.trim() != _lastFetchedEmail ||
          passwordController.text.trim() != _lastFetchedPassword) {
        await GetIt.I<CredentialManagerService>().saveCredentials(
          emailController.text.trim(),
          passwordController.text.trim(),
        );
      }

      await GetIt.I<AnalyticsService>().identifyUser(userData.id, 'staff');
      await GetIt.I<AnalyticsService>().trackEvent(
        'user_login',
        parameters: {'status': 'success', 'type': userData.type.name},
      );

      if (mounted) {
        context.read<UserCubit>().setUserModel(userData);
      }

      var tenant = userData.tenant;
      var userType = userData.type;
      var notificationService = GetIt.I<NotificationService>();
      var hasPermission = await notificationService.hasPermission();

      if (tenant == null) {
        await GetIt.I<AnalyticsService>().trackEvent('skip_tenant_selection');

        if (mounted) {
          showTimedModalNotice(
            context: context,
            duration: const Duration(seconds: 3),
            icon: Icons.error_outline_outlined,
            iconColor: Theme.of(context).colorScheme.primary,
            text: "You haven't finished creating your tenant",
            onComplete: (_) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => TenantScreen()),
              );
            },
          );
        }
      } else {
        if (mounted) {
          if (hasPermission) {
            Widget target;
            if (tenant.type == TenantType.ORGANIZATION) {
              target = userType == UserType.STAFF
                  ? const StaffOrganizationHost()
                  : const StudentOrganizationHost();
            } else {
              target = userType == UserType.STAFF
                  ? const StaffAppHost()
                  : const StudentAppHost();
            }

            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => target),
              (_) => false,
            );
          } else {
            await GetIt.I<AnalyticsService>().trackEvent(
              'notifications_disabled',
              parameters: {'type': userType.name},
            );
            if (mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const NotificationScreen()),
                    (_) => false,
              );
            }
          }
        }
      }
    } on InvalidCredentialException {
      await GetIt.I<AnalyticsService>().trackEvent(
        'user_login',
        parameters: {'status': 'failed', 'error': 'invalid_credentials'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "Invalid E-mail or Password",
          onComplete: (_) {},
        );
      }
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'user_login',
        parameters: {'status': 'failed', 'error': 'unknown_error'},
      );
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "An error has occurred",
          onComplete: (_) {},
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    emailFocusNode.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    emailController.addListener(() {
      if (emailSubmitted) {
        emailSubmitted = false;
        formKey.currentState?.validate();
      }
    });
    passwordController.addListener(() {
      if (passwordSubmitted) {
        passwordSubmitted = false;
        formKey.currentState?.validate();
      }
    });

    emailFocusNode.addListener(() {
      if (!emailFocusNode.hasFocus) {
        _onEmailBlur();
      }
    });

    _checkSavedCredentials();
  }

  void _onEmailBlur() {
    var email = emailController.text.trim();
    if (validateEmail(email, isSubmitted: true) == null) {
      if (email != _lastFetchedEmail) {
        _checkSavedCredentials();
      }
    }
  }

  Future<void> _checkSavedCredentials() async {
    var credentials =
    await GetIt.I<CredentialManagerService>().getCredentials();

    if (credentials != null && mounted) {
      setState(() {
        _lastFetchedEmail = credentials.username;
        _lastFetchedPassword = credentials.password;
        emailController.text = credentials.username ?? '';
        passwordController.text = credentials.password ?? '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(fullscreenSpacing),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.topLeft,
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back_outlined,
                              size: 25,
                            ),
                          ),
                        ),
                        Image.asset(
                          'assets/images/yaspo_logo.png',
                          width: 103,
                          height: 56,
                        ),
                        const SizedBox(height: 40),
                        Text(
                          'Get back to learning!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w400,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 48),
                        ThemedInputField(
                          controller: emailController,
                          focusNode: emailFocusNode,
                          onFieldSubmitted: (_) => _onEmailBlur(),
                          labelText: 'E-mail',
                          hintText: 'somename@example.edu.eg',
                          primaryColored: true,
                          testKey: "email",
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          validator: (input) =>
                              validateEmail(input, isSubmitted: emailSubmitted),
                        ),
                        const SizedBox(height: 10),
                        ThemedInputField(
                          obscureText: true,
                          toggleVisibilityButton: true,
                          controller: passwordController,
                          labelText: 'Password',
                          testKey: "password",
                          primaryColored: true,
                          textInputAction: TextInputAction.done,
                          hintText: '•••••••••••',
                          autofillHints: const [AutofillHints.password],
                          validator: (input) => validatePassword(
                            input,
                            isSubmitted: passwordSubmitted,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Align(
                          alignment: Alignment.centerRight,
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                  const ForgetPasswordScreen(),
                                ),
                              );
                            },
                            child: Text(
                              "Forgot Password?",
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PrimaryButton(
                  text: "Login",
                  enabled: !loading,
                  onPressed: login,
                  testKey: "login_button",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

