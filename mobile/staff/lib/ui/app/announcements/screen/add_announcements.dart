import 'package:flutter/material.dart';
import 'package:yaspo_educators/services/announcement_service.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/values/spaces.dart';

class AddAnnouncements extends StatefulWidget {
  const AddAnnouncements({super.key, required this.name});

  final String name;

  @override
  State<AddAnnouncements> createState() => _AddAnnouncementsState();
}

class _AddAnnouncementsState extends State<AddAnnouncements> {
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
      isButtonEnabled = addController.text
          .trim()
          .isNotEmpty;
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
      final newAnnouncement = await AnnouncementServices().addAnnouncement(
        content: addController.text.trim(),
        authorName: widget.name,
      );

      if (!mounted) return;
      Navigator.pop(context, newAnnouncement);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('sorry: Failed to add announcement'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: SingleChildScrollView(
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
                      color: Theme
                          .of(context)
                          .colorScheme
                          .onPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 33),
              Form(
                key: formKey,
                child: TextFormField(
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
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: ElevatedButton(
          onPressed: isButtonEnabled && !isSubmitting
              ? submitAnnouncement
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: isButtonEnabled
                ? colorScheme.primary
                : colorScheme.onPrimary.withValues(alpha: 0.3),
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: isSubmitting
              ? const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
              : Text(
            'Post Announcement',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: colorScheme.surface,
            ),
          ),
        ),
      ),
    );
  }
}
