import 'package:flutter/material.dart';
import 'package:yaspo_educators/values/spaces.dart';

class AddStudentScreen extends StatelessWidget {
  const AddStudentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text(
      //     'Student', // Changed name to Student
      //     style: TextStyle(
      //       fontSize: 24,
      //       fontWeight: FontWeight.bold,
      //       color: Theme.of(context).colorScheme.onPrimary,
      //     ),
      //   ),
      //   actions: [
      //     IconButton(
      //       icon: Icon(
      //         Icons.person, // Changed icon to person
      //         size: 32,
      //         color: Theme.of(context).colorScheme.onPrimary,
      //       ),
      //       onPressed: () {},
      //     ),
      //   ],
      // ),
      body: Padding(
        padding: const EdgeInsets.all(fullscreenSpacing),
        child: Column(
          children: [
            ListView.builder(
              itemCount: 10, //
              itemBuilder: (context, index) {
                return StudentListItem(
                  name: 'Ahmed ُElbelehy',
                  onTap: () {
                    //
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class StudentListItem extends StatelessWidget {
  final String name;
  final VoidCallback onTap;

  const StudentListItem({super.key, required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Container(
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 5,
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.purple,
                child: Image.asset(
                  "assets/images/profile_picture.png",
                  width: 50,
                  height: 50,
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 24),
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,

                  ),
                ),
              ),
              Icon(Icons.more_vert, color: Colors.black),
            ],
          ),
        ),
      ),
    );
  }
}
