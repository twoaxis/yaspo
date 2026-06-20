using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Domain.Enums;

namespace Domain.Entities;

public class Question
{
    public string Id { get;  set; } = null!;
    public string QuizId { get; set; } = null!;
    public Quiz Quiz { get; set; } = null!;
    public string Title { get; set; } = null!;
    public QuestionType Type { get; set; } = QuestionType.MultipleChoice;
    public string? ModelAnswer { get; set; }
    public int CorrectAnswerIndex { get; set; } 
    public int Points { get; set; }
    public ICollection<Answer> Answers { get; set; } = [];

    public Question() { }

    public Question(string id, string quizId, string title, QuestionType type, string? modelAnswer, int correctAnswerIndex, int points, ICollection<Answer> answers)
    {
        Id = id;
        QuizId = quizId;
        Title = title;
        Type = type;
        ModelAnswer = modelAnswer;
        CorrectAnswerIndex = correctAnswerIndex;
        Points = points;
        Answers = answers;
    }
}
