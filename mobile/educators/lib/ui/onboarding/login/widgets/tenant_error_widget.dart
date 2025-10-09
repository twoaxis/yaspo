import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/onboarding/login/widgets/exception_container.dart';

class TenantErrorDialog extends StatefulWidget {
  const TenantErrorDialog({super.key});

  @override
  State<TenantErrorDialog> createState() => _TenantErrorDialogState();
}

class _TenantErrorDialogState extends State<TenantErrorDialog> {
  bool enabled = true;

  Future<void> _openRegistrationSite() async {
    setState(() => enabled = false);

    const url = 'https://app.yaspo.twoaxis.org/';
    final uri = Uri.parse(url);

    await launchUrl(uri, mode: LaunchMode.externalApplication);

    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => enabled = true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ExceptionContainer(
            color: colorScheme.onPrimary,
            loginException: "You haven't finished regestration.",
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: enabled ? _openRegistrationSite : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: enabled
                    ? colorScheme.primary
                    : colorScheme.surfaceContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                enabled ? 'Finish signup' : 'Loading...',
                style: TextStyle(
                  color: enabled
                      ? colorScheme.surface
                      : colorScheme.surfaceContainer,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.only(right: 8, bottom: 8),
      actions: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Close',
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
