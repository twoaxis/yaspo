import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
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
import 'package:yaspo_mobile/abstract/notification_service.dart';
import 'package:yaspo_mobile/util/payment_formatters.dart';
import 'package:yaspo_mobile/util/token_util.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class TenantPaymentScreen extends StatefulWidget {
  const TenantPaymentScreen({
    super.key,
    required this.tenantPlan,
    required this.tenantName,
    this.isOrganization = false,
  });

  final String tenantPlan;
  final String tenantName;
  final bool isOrganization;

  @override
  State<TenantPaymentScreen> createState() => _TenantPaymentScreenState();
}

class _TenantPaymentScreenState extends State<TenantPaymentScreen> {
  final TextEditingController cardHolderController = TextEditingController();
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();
  
  bool isButtonEnabled = false;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    cardHolderController.addListener(_checkInput);
    cardNumberController.addListener(_checkInput);
    expiryController.addListener(_checkInput);
    cvvController.addListener(_checkInput);
  }

  void _checkInput() {
    setState(() {
      isButtonEnabled = cardHolderController.text.trim().isNotEmpty &&
          cardNumberController.text.trim().length == 16 &&
          expiryController.text.trim().length == 7 && // MM/YYYY
          cvvController.text.trim().length == 3;
    });
  }

  @override
  void dispose() {
    cardHolderController.dispose();
    cardNumberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.dispose();
  }

  void submitPayment() async {
    if (!isButtonEnabled || isSubmitting) return;
    setState(() => isSubmitting = true);
    
    final payment = {
      "cardHolderName": cardHolderController.text.trim(),
      "cardNumber": cardNumberController.text.trim(),
      "expiry": expiryController.text.trim(),
      "cvv": cvvController.text.trim(),
    };

    try {
      if (widget.isOrganization) {
        await GetIt.I<TenantService>().createOrganization(
          widget.tenantName,
          widget.tenantPlan,
          payment,
        );
      } else {
        await GetIt.I<TenantService>().createTenant(
          widget.tenantName,
          widget.tenantPlan,
          payment,
        );
      }

      await refreshUserToken();

      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.check_circle_outline,
          iconColor: Theme.of(context).colorScheme.tertiary,
          text: "Subscription active! Welcome aboard.",
          onComplete: (_) async {
            bool hasPermission = await GetIt.I<NotificationService>().hasPermission();
            if (!hasPermission && mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const NotificationScreen()),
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
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: "Payment failed. Please check your card details.",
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: const Text(
          "Payment",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Text(
                  "Finalize Subscription",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Plan: ${widget.tenantPlan.toUpperCase()}",
                  style: const TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 40),
                
                ThemedInputField(
                  controller: cardHolderController,
                  labelText: "Cardholder Name",
                  hintText: "e.g. Mohamed Eldahtoury",
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                  ],
                ),
                const SizedBox(height: 20),
                ThemedInputField(
                  controller: cardNumberController,
                  labelText: "Card Number",
                  hintText: "1234 1234 1234 1234",
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ThemedInputField(
                        controller: expiryController,
                        labelText: "Expiry",
                        hintText: "MM/YYYY",
                        textInputAction: TextInputAction.next,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
                          LengthLimitingTextInputFormatter(7),
                          ExpiryDateFormatter(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ThemedInputField(
                        controller: cvvController,
                        labelText: "CVV",
                        hintText: "123",
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 48),
                PrimaryButton(
                  text: isSubmitting ? "Processing..." : "Complete Payment",
                  onPressed: submitPayment,
                  enabled: isButtonEnabled && !isSubmitting,
                ),
                const SizedBox(height: 24),
                const Text(
                  "Secure Mock Transaction",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                const Text(
                  "No real charges will be applied.",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
