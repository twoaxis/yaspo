import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/onboarding/tenant/tenant_class_name_screen.dart';

class TenantPlanWidget extends StatelessWidget {
  const TenantPlanWidget({
    super.key,
    required this.tenantText,
    required this.tenantPrice,
    required this.isOrganization,
    required this.children,
  });

  final String tenantText;
  final String tenantPrice;
  final bool isOrganization;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 360,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tenantText,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w400,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              RichText(
                text: TextSpan(
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  children: [
                    TextSpan(
                      text: '\$$tenantPrice',
                      style: TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: '/month',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Column(children: children),
            ],
          ),
          PrimaryButton(
            text: "Choose",
            onPressed: () async {
              await GetIt.I<AnalyticsService>().trackEvent(
                'select_billing_plan',
                parameters: {'plan_name': tenantText.toLowerCase()},
              );
              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        TenantClassNameScreen(
                          tenantPlan: tenantText,
                          isOrganization: isOrganization,
                        ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
