import 'package:flutter/material.dart';
import 'package:yaspo_educators/theme/color_scheme.dart';
<<<<<<< HEAD
=======
//import 'package:yaspo_educators/ui/app/more/widget/custom_padding.dart';
>>>>>>> 3f62dc7 (add auth api)
import 'package:yaspo_educators/ui/app/student/screens/add_student_screen.dart';
import 'package:yaspo_educators/ui/common/custom_padding.dart';
import 'package:yaspo_educators/values/spaces.dart';

class StudentScreen extends StatelessWidget {
  const StudentScreen({super.key});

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
                    size: 24,
                    color: colorScheme.onPrimary,
                  ),
                ),
                Text(
                  'Students',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(
                    Icons.add,
                    size: 32,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddStudentScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: List.generate(20, (index) {
                    return
                    //   CustomPadding( child:
                    Row(
                      children: [
                        ClipRRect(
                          child: Image.asset(
                            "assets/images/profile_picture.png",
                            width: 50,
                            height: 50,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Ahmed Elbelehy',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                            ),
                            softWrap: true,
                            overflow: TextOverflow.visible,
                          ),
                        ),

                        Icon(
                          Icons.more_vert,
                          color: colorScheme.onPrimary,
                          size: 30,
                        ),
                      ],
                      //   ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
