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

    public async Task<QuizDto> GetQuizById(string quizId , string tenantId)
    {
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		var quiz = await _quizRepository.GetQuizById(quizId , classes[0].Id) ?? throw new QuizNotFoundException();

		var quizDto = new QuizDto
        {
            Id = quiz.Id,
            Title = quiz.Title,
            IsPublished = quiz.IsPublished,
            TimeLimitInMinutes = quiz.TimeLimitInMinutes,
            Questions = [.. quiz.Questions.Select(q => new QuestionDto
            {
                Id = q.Id,
                Title = q.Title,
                CorrectAnswerIndex = q.CorrectAnswerIndex,
                Answers = [.. q.Answers.Select(a => new AnswerDto
                {
                    Id = a.Id,
                    Text = a.Text
                })]
			})]
		};

        return quizDto;
    }

    public async Task<string> CreateQuiz(string tenantId, string title, bool isPublished, string educatorId, int TimeLimitInMinutes, ICollection<Question> questions)
    {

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

        await _quizRepository.CreateQuiz(uuid, title, isPublished, educatorId, TimeLimitInMinutes, classes[0].Id, questionList);

		return uuid;
    }

    public async Task UpdateQuiz(string quizId, string title, bool isPublished, string educatorId, int TimeLimitInMinutes, ICollection<Question> questions)
    {
        var existingQuiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();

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

        await _quizRepository.UpdateQuiz(existingQuiz.Id , newTitle, newIsPublished, newTimeLimit, newQuestions);

    }

    public async Task DeleteQuiz(string quizId, string tenantId)
    {
		var existingQuiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();

		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		if (classes[0].Id != existingQuiz.ClassId)
		{
			throw new InvalidTenantException();
		}

		await _quizRepository.DeleteQuiz(quizId);
    }
}
