using Application.DTOs.Quiz;
using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Application.Services;

public class QuizService(IQuizRepository quizRepository ,IClassRepository classRepository)
{
    private readonly IQuizRepository _quizRepository = quizRepository;
    private readonly IClassRepository _classRepository = classRepository;
    public async Task<ICollection<QuizResponseDto>> GetAllQuizzes(string tenantId)
    {
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		ICollection<Quiz> quizzes = await _quizRepository.GetAllQuizzes(classes[0].Id);

        var quizDtos = quizzes.Select(q => new QuizResponseDto
        {
            Id = q.Id,
            Title = q.Title,
            IsPublished = q.IsPublished,
            QuestionsCount = q.Questions.Count
        }).ToList();

        return quizDtos;

    }

    public async Task<QuizDto> GetQuizByIdAsync(string quizId , string tenantId)
    {
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		var quiz = await _quizRepository.GetQuizByIdAsync(quizId , classes[0].Id);
        if (quiz == null)
        {
            throw new QuizNotFoundException();
        }
        var quizDto = new QuizDto
        {
            Id = quiz.Id,
            Title = quiz.Title,
            IsPublished = quiz.IsPublished,
            TimeLimitInMinutes = quiz.TimeLimitInMinutes,
            Questions = quiz.Questions.Select(q => new QuestionDto
            {
                Id = q.Id,
                Title = q.Title,
                CorrectAnswerIndex = q.CorrectAnswerIndex,
                Answers = q.Answers.Select(a => new AnswerDto
                {
                    Id = a.Id,
                    Text = a.Text
                }).ToList()
            }).ToList()
        };

        return quizDto;
    }

    public async Task<QuizResponseDto> CreateQuiz( string tenantId, string title, bool isPublished, string educatorId, int TimeLimitInMinutes, ICollection<Question> questions)
    {

        if(educatorId == null)
        {
           throw new UserNotFoundException();
        }

        var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

        if(TimeLimitInMinutes <= 0)
        {
            throw new OutOfRangeException();
        }

        foreach (var question in questions)
        {
            if (question.CorrectAnswerIndex < 0 || question.CorrectAnswerIndex >= question.Answers.Count)
            {
                throw new OutOfRangeException();
            }
        }

        var uuid = Guid.NewGuid().ToString();

        var questionList = new List<Question>();
        foreach (var question in questions)
        {
            var quid = Guid.NewGuid().ToString();
            var q = new Question
            {
                Id = quid,
                Title = question.Title,
                CorrectAnswerIndex = question.CorrectAnswerIndex,
            };

            foreach (var answer in question.Answers)
            {
                var auid = Guid.NewGuid().ToString();
                q.Answers.Add(new Answer
                {
                    Id = auid,
                    Text = answer.Text,
                });
            }

            questionList.Add(q);
        }

        await _quizRepository.CreateQuizAsync(uuid, title, isPublished, educatorId, TimeLimitInMinutes, classes[0].Id, questionList);

        return new QuizResponseDto
        {
            Id = uuid,
            Title = title,
            IsPublished = isPublished,
            QuestionsCount = questions.Count
        };
    }

    public async Task UpdateQuiz(string quizId, string title, bool isPublished, string educatorId, int TimeLimitInMinutes, ICollection<Question> questions)
    {
        var existingQuiz = await _quizRepository.GetQuizByIdAsync(quizId) ?? throw new QuizNotFoundException();

        if (existingQuiz.IsPublished || existingQuiz.Questions.Count == 0)
        {
            throw new InvalidOperationException();
        }

        if (TimeLimitInMinutes <= 0)
        {
            throw new OutOfRangeException();
        }

        foreach (var question in questions)
        {
            if (question.CorrectAnswerIndex < 0 || question.CorrectAnswerIndex >= question.Answers.Count)
            {
                throw new OutOfRangeException();
            }
        }

        var newTitle = string.IsNullOrEmpty(title) ? existingQuiz.Title : title;
        var newIsPublished = string.IsNullOrEmpty(isPublished.ToString()) ?existingQuiz.IsPublished :isPublished;
        var newTimeLimit = string.IsNullOrEmpty(TimeLimitInMinutes.ToString()) ? existingQuiz.TimeLimitInMinutes : TimeLimitInMinutes;

         var newQuestions = new List<Question>();

        foreach (var question in questions)
        {
            var quid = Guid.NewGuid().ToString();
            var q = new Question
            {
                Id = quid,
                Title = question.Title,
                CorrectAnswerIndex = question.CorrectAnswerIndex,
                QuizId = existingQuiz.Id

            };

            foreach (var answerText in question.Answers)
            {
                var auid = Guid.NewGuid().ToString();
                q.Answers.Add(new Answer
                {
                    Id = auid,
                    Text = answerText.Text,
                  
                });
            }

            newQuestions.Add(q);
        }

        await _quizRepository.UpdateQuizAsync(existingQuiz.Id , newTitle, newIsPublished, newTimeLimit, newQuestions);

    }

    public async Task DeleteQuiz(string quizId, string educatorId)
    {
        var existingQuiz = await _quizRepository.GetQuizByIdAsync(quizId);
        if (existingQuiz == null)
        {
            throw new QuizNotFoundException();
        }
        if (existingQuiz.EducatorId != educatorId)
        {
            throw new UnauthorizedAccessException();
        }
        await _quizRepository.DeleteQuizAsync(quizId);
    }
}
