import re

with open('backend/Application/Services/QuizService.cs', 'r') as f:
    content = f.read()

content = content.replace(
    "if(currentTime < quizSession.StartTime || currentTime > quizSession.EndTime)",
    "if(currentTime < quizSession.StartTime || currentTime > quizSession.EndTime.AddMinutes(2))"
)

with open('backend/Application/Services/QuizService.cs', 'w') as f:
    f.write(content)
