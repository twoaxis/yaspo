import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/announcement_service.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/theme/color_scheme.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AddAnnouncement extends StatefulWidget {
  const AddAnnouncement({super.key});

  @override
  State<AddAnnouncement> createState() => _AddAnnouncementState();
}

class _AddAnnouncementState extends State<AddAnnouncement> {
  final TextEditingController addController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  bool isButtonEnabled = false;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    addController.addListener(checkInput);
  }

  void checkInput() {
    setState(() {
      isButtonEnabled = addController.text.trim().isNotEmpty;
    });
  }

  @override
  void dispose() {
    addController.dispose();
    super.dispose();
  }

  Future<void> submitAnnouncement() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => isSubmitting = true);
    try {
      var newAnnouncement = await GetIt.I<AnnouncementService>()
          .addAnnouncement(
            context.read<UserCubit>().state!.name,
            addController.text.trim(),
          );

      if (mounted) Navigator.pop(context, newAnnouncement);
    } catch (e) {
      if (mounted) {
        showTimedModalNotice(
          context: context,
          duration: Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: colorScheme.primary,
          text: "Failed to add announcement",
          onComplete: (_) {},
        );
      }
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 27),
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
                  'New Announcement',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 33),
            Form(
              key: formKey,
              child: TextFormField(
                key: Key("add_announcement_button"),
                controller: addController,
                textInputAction: TextInputAction.newline,
                maxLines: 13,
                decoration: InputDecoration(
                  hintText: 'Whats on your mind?',
                  hintStyle: TextStyle(
                    color: colorScheme.onPrimary.withValues(alpha: 0.5),
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: colorScheme.onPrimary.withValues(alpha: 0.5),
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: colorScheme.onPrimary.withValues(alpha: 0.5),
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: colorScheme.primary,
                      width: 1.0,
                    ),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter the new announcement';
                  }
                  return null;
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: PrimaryButton(
          text: isSubmitting ? "Posting..." : "Post Announcement",
          onPressed: submitAnnouncement,
          enabled: isButtonEnabled && !isSubmitting,
        ),
      ),
    );
  }
}
