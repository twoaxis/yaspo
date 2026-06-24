# Creating and Managing Assignments

Assignments are core to the Yaspo learning experience. They allow educators to set tasks, accept file uploads (securely stored via AWS S3), and provide grades and feedback.

## Creating a New Assignment

1. Navigate to the **Assignments** tab in your class dashboard (`/staff/assignments`).
2. Click the **Create New Assignment** button (`/staff/assignments/new`).
3. **Fill in the Details**:
   - **Title**: A clear name for the task.
   - **Description**: Detailed instructions for what the student must do.
   - **Max Grade**: The maximum possible score (e.g., 100).
   - **Due Date**: The deadline for submission.
4. **Publish**: Save and publish the assignment. This automatically notifies enrolled students.

## Editing an Existing Assignment

If you made a typo or need to extend a deadline:
1. Go to the **Assignments** list.
2. Click on the specific assignment to view its details (`/staff/assignments/:id`).
3. Click **Edit** (`/staff/assignments/:id/edit`).
4. Update the necessary fields and save.

## Reviewing Submissions and Grading

Once students begin submitting their work:
1. Navigate to the specific assignment's details page.
2. Click on **View Submissions** (`/staff/assignments/:id/submissions`).
3. You will see a list of all students. Students who have submitted will have their uploaded files available for download.
4. Review the student's work.
5. Enter a grade (up to the Max Grade) and provide any optional feedback.
6. Save the grade. The student's Grade Sheet will automatically update.

## Finishing an Assignment

When the grading period is over and you want to lock the assignment from further submissions:
1. Navigate to the assignment details.
2. Select **Finish Assignment** (`/staff/assignments/:id/finish`).
3. Confirm your action. This moves the assignment to a read-only state for both you and the students.
