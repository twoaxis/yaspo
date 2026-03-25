import re

files = [
    'web/src/services/announcement.service.js',
    'web/src/services/assignment.service.js',
    'web/src/services/grades.service.js',
    'web/src/services/quizzes.service.js'
]

for path in files:
    with open(path, 'r') as f:
        content = f.read()

    lines = content.split('\n')
    new_lines = []

    for line in lines:
        if 'async ' in line and ')' in line and '{' in line and not line.strip().startswith('//'):
            method_match = re.search(r'(async\s+\w+)\s*\((.*?)\)', line)
            if method_match:
                params = method_match.group(2).strip()
                if params and "classId = 'single'" not in params:
                    new_params = params + ", classId = 'single'"
                    line = line.replace(f'({params})', f'({new_params})')
                elif not params:
                    line = line.replace('()', "(classId = 'single')")

        # Safe URL replacements
        line = re.sub(r'`/announcements`', r'`/classes/${classId}/announcements`', line)
        line = re.sub(r'`/announcements/(.*?)`', r'`/classes/${classId}/announcements/\1`', line)

        line = re.sub(r'`/assignments`', r'`/classes/${classId}/assignments`', line)
        line = re.sub(r'`/assignments/(.*?)`', r'`/classes/${classId}/assignments/\1`', line)

        line = re.sub(r'`/grade-sheets`', r'`/classes/${classId}/grade-sheets`', line)
        line = re.sub(r'`/grade-sheets/(.*?)`', r'`/classes/${classId}/grade-sheets/\1`', line)

        line = re.sub(r'`/quizzes`', r'`/classes/${classId}/quizzes`', line)
        line = re.sub(r'`/quizzes/(.*?)`', r'`/classes/${classId}/quizzes/\1`', line)

        # fix the multi-line parameter definitions that got mangled previously:
        line = line.replace("visible,\n\t}) {", "visible,\n\t}, classId = 'single') {")
        line = line.replace("due_date, visible },\n\t) {", "due_date, visible },\n\tclassId = 'single'\n\t) {")

        new_lines.append(line)

    with open(path, 'w') as f:
        f.write('\n'.join(new_lines))
