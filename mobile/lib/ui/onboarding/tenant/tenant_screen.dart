import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/onboarding/tenant/tenant_details_widget.dart';
import 'package:yaspo_mobile/ui/onboarding/tenant/tenant_plan_screen.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class TenantScreen extends StatelessWidget {
  const TenantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(fullscreenSpacing),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "How do you plan on using YASPO?",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w400,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  height: 551,
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          SizedBox(height: 10),
                          Image.asset(
                            'assets/images/single-class.png',
                            width: 92.72,
                            height: 110,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Single Class",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w400,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 35),
                          Text(
                            "A simple setup for one class or a small group.",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TenantDetailsWidget(text: "No multiple classes."),
                          const SizedBox(height: 8),
                          TenantDetailsWidget(
                            text: "Multiple staff/educators.",
                          ),
                          const SizedBox(height: 8),
                          TenantDetailsWidget(
                            text: "You can upgrade to organization later.",
                          ),
                        ],
                      ),
                      PrimaryButton(
                        text: "Create a single class",
                        onPressed: () async {
                          await GetIt.I<AnalyticsService>().trackEvent(
                            'select_tenant_type',
                            parameters: {'tenant_type': 'single_class'},
                          );
                          if (context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TenantPlanScreen(isOrganization: false),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 29),
                Container(
                  height: 551,
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        children: [
                          Image.asset(
                            'assets/images/organization.png',
                            width: 92.72,
                            height: 110,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Organization",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w400,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 35),
                          Text(
                            "Designed for schools, universities, or any large education institute.",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TenantDetailsWidget(
                            text:
                                "Manage multiple classes within the organization.",
                          ),
                          const SizedBox(height: 8),
                          TenantDetailsWidget(
                            text: "Multiple staff/educators.",
                          ),
                          const SizedBox(height: 8),
                          TenantDetailsWidget(
                            text: "Can not downgrade to a single class.",
                          ),
                        ],
                      ),
                      PrimaryButton(
                        text: "Create an organization",
                        onPressed: () async {
                          await GetIt.I<AnalyticsService>().trackEvent(
                            'select_tenant_type',
                            parameters: {'tenant_type': 'organization'},
                          );

                          if (context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => TenantPlanScreen(isOrganization: true),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
