import re

path = 'mobile/lib/services/remote_grade_sheet_service.dart'
with open(path, 'r') as f:
    content = f.read()

content = content.replace('Future<void> updateGradeSheetVisibility(String gradeSheetId, bool visible) async {', "Future<void> updateGradeSheetVisibility(String gradeSheetId, bool visible, [String classId = 'single']) async {")
content = content.replace('Future<void> updateGradeSheetVisibility(\n    String gradeSheetId,\n    bool visible,\n  ) async {', "Future<void> updateGradeSheetVisibility(\n    String gradeSheetId,\n    bool visible,\n    [String classId = 'single']\n  ) async {")

with open(path, 'w') as f:
    f.write(content)
