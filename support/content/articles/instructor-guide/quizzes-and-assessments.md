# Quizzes and Assessments

Yaspo features a powerful built-in quiz engine. You can create multiple-choice, true/false, or short-answer quizzes that students take within a secure, time-tracked environment.

## Creating a Quiz

1. Navigate to the **Quizzes** tab in your class dashboard (`/staff/quizzes`).
2. Click on **Create Quiz** (`/staff/quizzes/create`).
3. **General Settings**:
   - Title and Description.
   - **Time Limit**: Set how long students have to complete the quiz once started.
   - **Availability**: Set open and close dates for the quiz window.
4. **Add Questions**:
   - Navigate to the questions editor (`/staff/quizzes/:id/questions`).
   - Add new questions, define the question type, and specify the correct answers.
   - Assign point values to each question.
5. **Publish**: Once your questions are set, publish the quiz.

## Editing a Quiz

You can edit a quiz before students begin taking it:
1. Go to the Quizzes list and click on the quiz.
2. Select **Edit** (`/staff/quizzes/:id/edit`) to change the title, time limit, or dates.
3. Access the questions editor to modify, add, or remove questions.

> **Warning**: Editing a quiz after students have already started or submitted it can cause grading inconsistencies.

## Viewing Submissions and Results

Yaspo automatically grades objective questions (like multiple choice).
1. Go to the quiz details page.
2. Click on **Submissions** (`/staff/quizzes/:id/submissions`).
3. You will see a breakdown of all students, their total score, and the time they took to complete the quiz.
4. You can click on an individual student to see exactly which questions they got right or wrong.

Quiz scores are automatically synced with the student's overall **Grade Sheet**.
