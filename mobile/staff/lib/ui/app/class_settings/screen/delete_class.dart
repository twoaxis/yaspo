import 'package:flutter/material.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
import 'package:yaspo_educators/ui/app/student/widget/custom_text_field.dart';
import 'package:yaspo_educators/ui/common/input/primary_button.dart';
import 'package:yaspo_educators/values/spaces.dart';

class DeleteClass extends StatelessWidget {
  const DeleteClass({super.key});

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
                  'Delete Class',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: 27),
            Center(
              child: Text(
                'All assignments, quizzes, grade sheets and\naccounts will be deleted.\nThis action cannot be undone. ',
                style: TextStyle(color: colorScheme.onPrimary, fontSize: 17),
              ),
            ),
            SizedBox(height: 48),
            CustomTextField(
              labelText: "Password:",
              controller: textFieldController,
              obscureText: true,
              textInputAction: TextInputAction.next,
              hintText: '••••••••••',
            ),
            SizedBox(height: 59),
            Spacer(),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(fullscreenSpacing),
        child: PrimaryButton(text: 'Delete Class', onPressed: () {}),
      ),
    );
  }
}
