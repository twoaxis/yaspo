import 'package:flutter/material.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/class_settings/screen/delete_class.dart';
import 'package:yaspo_educators/ui/app/student/widget/custom_text_field.dart';
import 'package:yaspo_educators/ui/common/input/primary_button.dart';
import 'package:yaspo_educators/values/spaces.dart';

class ClassInfo extends StatelessWidget {
  const ClassInfo({super.key});

  @override
  Widget build(BuildContext context) {
    TextEditingController textFieldController = TextEditingController();
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 27),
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
                  'Class Info',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 27),
            CustomTextField(
              labelText: "Name:",
              controller: textFieldController,
              obscureText: false,
              textInputAction: TextInputAction.next,
              hintText: 'Math 2025',
            ),
            SizedBox(height: 59),
            Center(
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DeleteClass()),
                  );
                },
                child: Text(
                  'Delete class permanently.',
                  style: TextStyle(color: colorScheme.primary, fontSize: 15),
                ),
              ),
            ),
            Spacer(),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(fullscreenSpacing),
        child: PrimaryButton(text: 'Save Changes', onPressed: () {}),
      ),
    );
  }
}
