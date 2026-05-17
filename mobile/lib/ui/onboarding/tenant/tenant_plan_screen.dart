import 'package:flutter/material.dart';
import 'package:yaspo_mobile/ui/onboarding/tenant/tenant_details_widget.dart';
import 'package:yaspo_mobile/ui/onboarding/tenant/tenant_plan_widget.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class TenantPlanScreen extends StatelessWidget {
  const TenantPlanScreen({super.key, required this.isOrganization});

  final bool isOrganization;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(fullscreenSpacing),
          child: SingleChildScrollView(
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
                      "Select a plan",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                if (isOrganization) ...[
                  TenantPlanWidget(
                    tenantText: 'Starter',
                    tenantPrice: '99.99',
                    isOrganization: isOrganization,
                    children: [
                      TenantDetailsWidget(text: "150 staff members (educators)"),
                      const SizedBox(height: 8),
                      TenantDetailsWidget(text: "1000 students."),
                      const SizedBox(height: 8),
                      TenantDetailsWidget(text: "Unlimited Classes."),
                    ],
                  ),
                  const SizedBox(height: 28),
                  TenantPlanWidget(
                    tenantText: 'Growth',
                    tenantPrice: '199.99',
                    isOrganization: isOrganization,
                    children: [
                      TenantDetailsWidget(text: "300 staff members."),
                      const SizedBox(height: 8),
                      TenantDetailsWidget(text: "3000 students."),
                      const SizedBox(height: 8),
                      TenantDetailsWidget(text: "Unlimited Classes."),
                      const SizedBox(height: 8),
                      TenantDetailsWidget(text: "AI assistant teacher."),
                    ],
                  ),
                  const SizedBox(height: 28),
                  TenantPlanWidget(
                    tenantText: 'Enterprise',
                    tenantPrice: '499.99',
                    isOrganization: isOrganization,
                    children: [
                      TenantDetailsWidget(text: "More than 3000 students."),
                      const SizedBox(height: 8),
                      TenantDetailsWidget(text: "Custom plans and pricing."),
                      const SizedBox(height: 8),
                      TenantDetailsWidget(text: "Special support."),
                    ],
                  ),
                ] else ...[
                  TenantPlanWidget(
                    tenantText: 'Basic',
                    tenantPrice: '9.99',
                    isOrganization: isOrganization,
                    children: [
                      TenantDetailsWidget(text: "3 staff members (educators)"),
                      const SizedBox(height: 8),
                      TenantDetailsWidget(text: "30 students."),
                    ],
                  ),
                  const SizedBox(height: 28),
                  TenantPlanWidget(
                    tenantText: 'Pro',
                    tenantPrice: '19.99',
                    isOrganization: isOrganization,
                    children: [
                      TenantDetailsWidget(
                        text: "10 staff members. (admin & educators)",
                      ),
                      const SizedBox(height: 8),
                      TenantDetailsWidget(text: "Add up to 100 students."),
                    ],
                  ),
                  const SizedBox(height: 28),
                  TenantPlanWidget(
                    tenantText: 'Premium',
                    tenantPrice: '49.99',
                    isOrganization: isOrganization,
                    children: [
                      TenantDetailsWidget(
                        text: "20 staff members. (admin & educators)",
                      ),
                      const SizedBox(height: 8),
                      TenantDetailsWidget(text: "Add up to 300 students."),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
