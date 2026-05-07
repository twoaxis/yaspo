import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/analytics_service.dart';
import 'package:yaspo_mobile/abstract/announcement_service.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';
import 'package:yaspo_mobile/cubit/user/user_cubit.dart';
import 'package:yaspo_mobile/ui/common/input/primary_button.dart';
import 'package:yaspo_mobile/ui/common/notice/timed_modal_notice.dart';
import 'package:yaspo_mobile/values/spaces.dart';

class AddAnnouncementScreen extends StatefulWidget {
  const AddAnnouncementScreen({super.key, this.classId = 'single'});
  final String classId;

  @override
  State<AddAnnouncementScreen> createState() => _AddAnnouncementScreenState();
}

class _AddAnnouncementScreenState extends State<AddAnnouncementScreen> {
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
            widget.classId,
          );
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_announcements',
        parameters: {'status': 'success'},
      );
      if (!mounted) return;
      showTimedModalNotice(
        context: context,
        duration: Duration(seconds: 3),
        icon: Icons.check_circle_outline,
        iconColor: Theme.of(context).colorScheme.tertiary,
        text: "Announcement added successfully",
        onComplete: (_) {
          Navigator.pop(context, newAnnouncement);
        },
      );
    } catch (e) {
      await GetIt.I<AnalyticsService>().trackEvent(
        'add_announcement',
        parameters: {'status': 'failed'},
      );
      if (mounted) {
        String msg = "Failed to add announcement";
        if (e is OfflineException) msg = e.message;

        showTimedModalNotice(
          context: context,
          duration: const Duration(seconds: 3),
          icon: Icons.error_outline_outlined,
          iconColor: Theme.of(context).colorScheme.primary,
          text: msg,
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
                          'New Announcement',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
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
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.5),
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.5),
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withValues(alpha: 0.5),
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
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

              PrimaryButton(
                text: isSubmitting ? "Posting..." : "Post Announcement",
                onPressed: submitAnnouncement,
                enabled: isButtonEnabled && !isSubmitting,
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
