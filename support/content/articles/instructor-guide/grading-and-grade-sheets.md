# Grading and Grade Sheets

The **Grade Sheet** is your centralized hub for monitoring student performance across all assignments and quizzes.

## Accessing the Grade Sheet

1. Navigate to your class dashboard.
2. Click on **Grade Sheets** in the navigation menu (`/staff/gradesheets`).
3. Here, you will see a spreadsheet-like view displaying all enrolled students as rows, and all gradable items (assignments and quizzes) as columns.

## Features of the Grade Sheet

### 1. Unified View
The grade sheet automatically aggregates data. When a quiz is auto-graded or when you manually enter a grade for an assignment, the scores instantly appear in the grade sheet.

### 2. Student Detail View
If you need to analyze a specific student's performance:
1. Click on the student's name in the grade sheet.
2. You will be taken to their individual Grade Page (`/staff/gradesheets/:id`).
3. This view provides a detailed breakdown of their submissions, missing work, and overall average.

### 3. Bulk Importing Data
Yaspo supports data ingestion for schools moving from older systems.
- While on the Grade Sheets page, look for the **Import** or **Upload** tools.
- You can upload CSV or Excel files (powered by `papaparse` and `node-xlsx`) to bulk update grades.
- Be sure to follow the provided template formatting to ensure accurate data mapping.

### 4. Exporting Data
You can also export your class's current grade sheet as a PDF (powered by `jspdf`) or a CSV file for your own records or for submission to school administration.
