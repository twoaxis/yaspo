using Application.DTOs.Quiz;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Threading.Tasks;

namespace Application.Services;

public class QuizService(IQuizRepository quizRepository ,IClassRepository classRepository)
{
    private readonly IQuizRepository _quizRepository = quizRepository;
    private readonly IClassRepository _classRepository = classRepository;
    public async Task<ICollection<QuizResponseDto>> GetAllQuizzes(string tenantId, UserType userType, string? studentId = null)
    {
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
        string classId = classes[0].Id;

		ICollection<Quiz> quizzes = await _quizRepository.GetAllQuizzes(classId);

        List<string> takenQuizIds = [];
        if (!string.IsNullOrEmpty(studentId))
        {
             var submissions = await _quizRepository.GetStudentSubmissions(studentId, classId);
             takenQuizIds = submissions.Select(s => s.QuizId).ToList();
        }

		var quizDtos = quizzes.Select(q => new QuizResponseDto
		{
			Id = q.Id,
			Title = q.Title,
			TotalPoints = q.TotalPoints,
			IsPublished = q.IsPublished,
			QuestionsCount = q.Questions.Count(),
            HasTaken = (userType == UserType.STUDENT) ? takenQuizIds.Contains(q.Id) : null,
			StartsAt = q.StartsAt.ToUniversalTime(),
			EndsAt = q.EndsAt.ToUniversalTime()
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
			TotalPoints = quiz.TotalPoints,
			IsPublished = quiz.IsPublished,
            TimeLimitInMinutes = quiz.TimeLimitInMinutes,
			StartsAt = quiz.StartsAt.ToUniversalTime(),
			EndsAt = quiz.EndsAt.ToUniversalTime(),
			Questions = [.. quiz.Questions.Select(q => new QuestionDto
            {
                Id = q.Id,
                Title = q.Title,
                CorrectAnswerIndex = q.CorrectAnswerIndex,
				points = q.Points,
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

			int answerIndex = 0;
			foreach (var answer in q.Answers)
			{
				question.Answers.Add(new Answer
				{
					Id = Guid.NewGuid().ToString(),
					Text = answer,
					Order = answerIndex
				});
				answerIndex++;
			}

			questions.Add(question);
		}


		var title = request.Title;
		var isPublished = request.IsPublished;
		var TimeLimitInMinutes = request.TimeLimitInMinutes;
		var startsAt = request.StartsAt ?? DateTime.UtcNow;
		var endsAt = request.EndsAt ?? startsAt.AddMinutes(TimeLimitInMinutes);

		if (request.StartsAt.HasValue && startsAt < DateTime.UtcNow)
		{
			throw new InvalidQuizException("Quiz start time cannot be in the past.");
		}

		if (endsAt <= startsAt)
		{
			throw new InvalidQuizException("Quiz end time must be after start time.");
		}

		await _quizRepository.CreateQuiz(uuid, title, isPublished, educatorId, startsAt, endsAt, TimeLimitInMinutes, classes[0].Id, questions);

		return uuid;
    }

    public async Task UpdateQuiz(string tenantId, string quizId, UpdateQuizRequestDto request)
    {
        var existingQuiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		if (classes[0].Id != existingQuiz.ClassId)
			throw new InvalidTenantException();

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
		var newStartsAt = request.StartsAt ?? existingQuiz.StartsAt;
		var newEndsAt = request.EndsAt ?? existingQuiz.EndsAt;

		var startChanged = request.StartsAt.HasValue;
		var endChanged = request.EndsAt.HasValue;

		if (startChanged && newStartsAt < DateTime.UtcNow)
		{
			throw new InvalidQuizException("Quiz start time cannot be in the past.");
		}

		if ((startChanged || endChanged) && newEndsAt <= newStartsAt)
		{
			throw new InvalidQuizException("Quiz end time must be after start time.");
		}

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

            int answerIndex = 0;
            foreach (var answerText in question.Answers)
            {
                q.Answers.Add(new Answer
                {
                    Id = Guid.NewGuid().ToString(),
                    Text = answerText,
                    Order = answerIndex
                });
                answerIndex++;
            }

            newQuestions.Add(q);
        }

        await _quizRepository.UpdateQuiz(existingQuiz.Id , newTitle, newIsPublished, newStartsAt, newEndsAt, newTimeLimit, newQuestions);

    }

	public async Task<QuizSessionResponseDto> StartQuiz(string tenantId, string studentId, string quizId)
	{
		var quiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
			
		if (classes[0].Id != quiz.ClassId)
		{
			throw new InvalidTenantException();
		}

        var submissions = await _quizRepository.GetStudentSubmissions(studentId, classes[0].Id);
        if (submissions.Any(s => s.QuizId == quizId))
        {
            throw new InvalidOperationException();
        }

		var startTime = DateTime.UtcNow;

		if(startTime < quiz.StartsAt || startTime > quiz.EndsAt)
		{
			throw new InvalidOperationException();
		}

		var endTime = startTime.AddMinutes(quiz.TimeLimitInMinutes);
		var quizSessionId = Guid.NewGuid().ToString();
		
		await _quizRepository.AddQuizSubmission(quizSessionId, quizId, studentId, startTime, endTime);

		return new QuizSessionResponseDto()
		{
			Id = quizSessionId,
			Title = quiz.Title,
			StartTime = startTime.ToUniversalTime(),
			EndTime = endTime.ToUniversalTime(),
			Questions = [.. quiz.Questions.Select(q => new QuizSessionQuestionDto
			{
				Id = q.Id,
				Title = q.Title,
				Answers = [.. q.Answers.Select(a => new AnswerDto
				{
					Id = a.Id,
					Text = a.Text
				})]
			})]
		};
	}

	public async Task<QuizResultDto> SubmitQuiz(string tenantId, string studentId, string quizId, List<QuizSubmissionAnswerDto> answers)
	{
		var quiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		if (classes[0].Id != quiz.ClassId)
		{
			throw new InvalidTenantException();
		}

		var quizSession = await _quizRepository.GetQuizSession(quizId, studentId) ?? throw new InvalidOperationException();

		var currentTime = DateTime.UtcNow;

		if(currentTime < quizSession.StartTime || currentTime > quizSession.EndTime)
		{
			throw new InvalidOperationException();
		}

		var uuid = Guid.NewGuid().ToString();
		int totalScore = 0;
		List<QuizSubmissionAnswer> submissionAnswers = [];

		foreach (var answer in answers)
		{
			var question = quiz.Questions.FirstOrDefault(q => q.Id == answer.QuestionId);
			if (question != null && answer.SelectedAnswerIndex == question.CorrectAnswerIndex)
			{
				totalScore += question.Points;
			}
			submissionAnswers.Add(new QuizSubmissionAnswer
			{
				Id = Guid.NewGuid().ToString(),
				QuestionId = answer.QuestionId,
				SelectedAnswerIndex = answer.SelectedAnswerIndex
			});
		}

		await _quizRepository.AddQuizSubmission(uuid, quizId, studentId, DateTime.UtcNow, totalScore, submissionAnswers);
		await _quizRepository.DeleteQuizSession(quizSession.Id);

        return new QuizResultDto
        {
            Score = totalScore,
            TotalPoints = quiz.TotalPoints
        };
	}

    public async Task<QuizResultDto> GetQuizScore(string tenantId, string studentId, string quizId)
    {
        var quiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
        var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

        if (classes[0].Id != quiz.ClassId)
        {
             throw new InvalidTenantException();
        }

        var submissions = await _quizRepository.GetStudentSubmissions(studentId, classes[0].Id);
        var submission = submissions.FirstOrDefault(s => s.QuizId == quizId);

        if (submission == null)
        {
             throw new QuizNotFoundException();
        }

        return new QuizResultDto
        {
            Score = submission.TotalScore,
            TotalPoints = quiz.TotalPoints
        };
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

	public async Task<List<QuizSubmissionListItemDto>> GetSubmissionsForQuiz(string quizId, string tenantId)
	{
		var quiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		if (classes[0].Id != quiz.ClassId)
		{
			throw new InvalidTenantException();
		}

		var submissions = await _quizRepository.GetQuizSubmissions(quizId);

		return submissions.Select(s => new QuizSubmissionListItemDto
		{
			Id = s.Id,
			QuizId = s.QuizId,
			StudentId = s.UserId,
			StudentName = s.User?.Name ?? "Unknown",
			SubmittedAt = s.SubmittedAt,
			TotalScore = s.TotalScore
		}).ToList();
	}

	public async Task<QuizSubmissionDetailDto> GetSubmissionDetails(string submissionId, string quizId, string tenantId)
	{
		var submission = await _quizRepository.GetSubmissionById(submissionId) ?? throw new QuizNotFoundException();

		if (submission.QuizId != quizId)
		{
			throw new QuizNotFoundException();
		}

		var quiz = submission.Quiz ?? await _quizRepository.GetQuizById(submission.QuizId);

		if (quiz == null)
		{
			throw new QuizNotFoundException();
		}

		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		if (classes[0].Id != quiz.ClassId)
		{
			throw new InvalidTenantException();
		}

		return new QuizSubmissionDetailDto
		{
			Id = submission.Id,
			QuizId = submission.QuizId,
			StudentId = submission.UserId,
			StudentName = submission.User?.Name ?? "Unknown",
			SubmittedAt = submission.SubmittedAt,
			TotalScore = submission.TotalScore,
			Answers = submission.Answers.Select(a => new QuizSubmissionAnswerDto
			{
				QuestionId = a.QuestionId,
				SelectedAnswerIndex = a.SelectedAnswerIndex
			}).ToList()
		};
	}

	public async Task<double> GetQuizAverageScore(string quizId, string tenantId)
	{
		var quiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		if (classes[0].Id != quiz.ClassId)
		{
			throw new InvalidTenantException();
		}

		var submissions = await _quizRepository.GetQuizSubmissions(quizId);

		if (submissions.Count == 0)
		{
			return 0;
		}

		return submissions.Average(s => s.TotalScore);
	}
	
}
