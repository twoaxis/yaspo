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

    public async Task<string> CreateQuiz(string tenantId, string educatorId, QuizRequestDto request)
    {

		if (request.TimeLimitInMinutes <= 0)
			throw new OutOfRangeException();

		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

        var uuid = Guid.NewGuid().ToString();

		var questions = new List<Question>();

		foreach (var q in request.Questions)
		{
			if (q.CorrectAnswer < 0 || q.CorrectAnswer >= q.Answers.Count)
				throw new OutOfRangeException();

			var question = new Question
			{
				Id = Guid.NewGuid().ToString(),
				Title = q.Title,
				CorrectAnswerIndex = q.CorrectAnswer,
				Points = q.Points
			};

			foreach (var answer in q.Answers)
			{
				question.Answers.Add(new Answer
				{
					Id = Guid.NewGuid().ToString(),
					Text = answer
				});
			}

			questions.Add(question);
		}


		var title = request.Title;
		var isPublished = request.IsPublished;
		var TimeLimitInMinutes = request.TimeLimitInMinutes;

		await _quizRepository.CreateQuiz(uuid, title, isPublished, educatorId, TimeLimitInMinutes, classes[0].Id, questions);

		return uuid;
    }

    public async Task UpdateQuiz(string quizId, string educatorId, UpdateQuizRequestDto request)
    {
        var existingQuiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();

        if (existingQuiz.IsPublished || existingQuiz.Questions.Count == 0)
        {
            throw new InvalidOperationException();
        }

        if (request.TimeLimitInMinutes <= 0)
        {
            throw new OutOfRangeException();
        }

       
        var newTitle = string.IsNullOrEmpty(request.Title) ? existingQuiz.Title : request.Title;
        var newIsPublished = string.IsNullOrEmpty(request.IsPublished.ToString()) ?existingQuiz.IsPublished : request.IsPublished;
        var newTimeLimit = string.IsNullOrEmpty(request.TimeLimitInMinutes.ToString()) ? existingQuiz.TimeLimitInMinutes : request.TimeLimitInMinutes;

        var newQuestions = new List<Question>();

        foreach (var question in request.Questions)
        {
			if (question.CorrectAnswer < 0 || question.CorrectAnswer >= question.Answers.Count)
			{
				throw new OutOfRangeException();
			}

            var q = new Question
            {
                Id = Guid.NewGuid().ToString(),
                Title = question.Title,
                CorrectAnswerIndex = question.CorrectAnswer,
				Points = question.Points,
				QuizId = existingQuiz.Id,

            };

            foreach (var answerText in question.Answers)
            {
                
                q.Answers.Add(new Answer
                {
                    Id = Guid.NewGuid().ToString(),
                    Text = answerText,
                  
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


	private static void ValidateTimeLimit(int minutes)
	{
		if (minutes <= 0)
			throw new OutOfRangeException();
	}

	private static List<Question> BuildQuestions<T>(IEnumerable<T> questionDtos)
		where T : class
	{
		var questions = new List<Question>();

		foreach (dynamic q in questionDtos)
		{
			if (q.CorrectAnswer < 0 || q.CorrectAnswer >= q.Answers.Count)
				throw new OutOfRangeException();

			var question = new Question
			{
				Id = Guid.NewGuid().ToString(),
				Title = q.Title,
				CorrectAnswerIndex = q.CorrectAnswer,
				Points = q.Points
			};

			foreach (var answer in q.Answers)
			{
				question.Answers.Add(new Answer
				{
					Id = Guid.NewGuid().ToString(),
					Text = answer.Text
				});
			}

			questions.Add(question);
		}

		return questions;
	}
}
