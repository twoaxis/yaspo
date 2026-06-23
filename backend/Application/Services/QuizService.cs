using Application.DTOs.Quiz;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Application.DTOs.Tenant;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Threading.Tasks;

namespace Application.Services;

public class QuizService(IQuizRepository quizRepository, IClassRepository classRepository, IUserRepository userRepository, IAIProvider aiProvider, IPlanEnforcementService planEnforcementService) : BaseClassService(classRepository, userRepository)
{
    private readonly IQuizRepository _quizRepository = quizRepository;
    private readonly IAIProvider _aiProvider = aiProvider;
    private readonly IPlanEnforcementService _planEnforcementService = planEnforcementService;

    public async Task<ICollection<QuizResponseDto>> GetAllQuizzes(TokenTenantDTO tenant, string classId, UserType userType, string userId)
    {
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);


		ICollection<Quiz> quizzes = await _quizRepository.GetAllQuizzes(resolvedClassId);

        List<string> takenQuizIds = [];
        if (userType == UserType.STUDENT)
        {
             var submissions = await _quizRepository.GetStudentSubmissions(userId, resolvedClassId);
             takenQuizIds = submissions?.Select(s => s.QuizId).ToList() ?? [];
        }

		var quizDtos = (quizzes ?? []).Select(q => new QuizResponseDto
		{
			Id = q.Id,
			Title = q.Title,
			TotalPoints = q.TotalPoints,
			IsPublished = q.IsPublished,
			QuestionsCount = q.Questions.Count(),
            HasTaken = (userType == UserType.STUDENT) ? takenQuizIds.Contains(q.Id) : null,
			StartsAt = q.StartsAt.ToUniversalTime(),
			EndsAt = q.EndsAt.ToUniversalTime(),
            AutoGrade = q.AutoGrade,
            ShowMarksAtEnd = q.ShowMarksAtEnd
		}).ToList();

        return quizDtos;

    }

    public async Task<QuizDto> GetQuizById(TokenTenantDTO tenant, string classId, string quizId, string userId)
    {
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var quiz = await _quizRepository.GetQuizById(quizId , resolvedClassId) ?? throw new QuizNotFoundException();

		var quizDto = new QuizDto
        {
            Id = quiz.Id,
            Title = quiz.Title,
			TotalPoints = quiz.TotalPoints,
			IsPublished = quiz.IsPublished,
            TimeLimitInMinutes = quiz.TimeLimitInMinutes,
			StartsAt = quiz.StartsAt.ToUniversalTime(),
			EndsAt = quiz.EndsAt.ToUniversalTime(),
            AutoGrade = quiz.AutoGrade,
            ShowMarksAtEnd = quiz.ShowMarksAtEnd,
			Questions = [.. quiz.Questions.Select(q => new QuestionDto
            {
                Id = q.Id,
                Title = q.Title,
                CorrectAnswerIndex = q.CorrectAnswerIndex,
				points = q.Points,
				Type = q.Type,
				ModelAnswer = q.ModelAnswer,
				Answers = [.. q.Answers.Select(a => new AnswerDto
                {
                    Id = a.Id,
                    Text = a.Text
                })]
			})]
		};

        return quizDto;
    }

    public async Task<string> CreateQuiz(TokenTenantDTO tenant, string classId, string educatorId, QuizRequestDto request, string userId)
    {

		if (request.TimeLimitInMinutes <= 0)
			throw new OutOfRangeException();

		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

        var uuid = Guid.NewGuid().ToString();

		var questions = new List<Question>();

		foreach (var q in request.Questions)
		{
		if (q.Type == QuestionType.MultipleChoice && (q.CorrectAnswer < 0 || q.CorrectAnswer >= q.Answers.Count))
			throw new OutOfRangeException();

			var question = new Question
			{
				Id = Guid.NewGuid().ToString(),
				Title = q.Title,
				CorrectAnswerIndex = q.CorrectAnswer,
				Points = q.Points,
				Type = q.Type,
				ModelAnswer = q.ModelAnswer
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

		if (request.StartsAt.HasValue && request.StartsAt.Value < DateTime.UtcNow.AddMinutes(-5))
		{
			throw new InvalidOperationException("Quiz start time cannot be in the past.");
		}

		if (request.StartsAt.HasValue && request.EndsAt.HasValue && request.EndsAt <= request.StartsAt)
		{
			throw new InvalidOperationException("Quiz end time must be after start time.");
		}

		var startsAt = request.StartsAt ?? DateTime.UtcNow;
		var endsAt = request.EndsAt ?? startsAt.AddMinutes(TimeLimitInMinutes);

		await _quizRepository.CreateQuiz(uuid, title, isPublished, educatorId, startsAt, endsAt, TimeLimitInMinutes, resolvedClassId, questions, request.AutoGrade, request.ShowMarksAtEnd);

		return uuid;
    }

    public async Task UpdateQuiz(TokenTenantDTO tenant, string classId, string quizId, UpdateQuizRequestDto request, string userId)
    {
        var existingQuiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		if (resolvedClassId != existingQuiz.ClassId)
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
        var newIsPublished = request.IsPublished;
        var newTimeLimit = request.TimeLimitInMinutes;
		var newStartsAt = request.StartsAt ?? existingQuiz.StartsAt;
		var newEndsAt = request.EndsAt ?? existingQuiz.EndsAt;

        if (newEndsAt <= newStartsAt)
        {
            throw new InvalidOperationException("Quiz end time must be after start time.");
        }


		var newQuestions = new List<Question>();

        foreach (var question in request.Questions)
        {
			if (question.Type == QuestionType.MultipleChoice && (question.CorrectAnswer < 0 || question.CorrectAnswer >= question.Answers.Count))
			{
				throw new OutOfRangeException();
			}

            var q = new Question
            {
                Id = Guid.NewGuid().ToString(),
                Title = question.Title,
                CorrectAnswerIndex = question.CorrectAnswer,
				Points = question.Points,
				Type = question.Type,
				ModelAnswer = question.ModelAnswer,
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

        await _quizRepository.UpdateQuiz(existingQuiz.Id , newTitle, newIsPublished, newStartsAt, newEndsAt, newTimeLimit, newQuestions, request.AutoGrade, request.ShowMarksAtEnd);
    }

	public async Task<QuizSessionResponseDto> StartQuiz(TokenTenantDTO tenant, string classId, string studentId, string quizId, string userId)
	{
		var quiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);
			
		if (resolvedClassId != quiz.ClassId)
		{
			throw new InvalidTenantException();
		}

        var submissions = await _quizRepository.GetStudentSubmissions(studentId, resolvedClassId);
        if (submissions.Any(s => s.QuizId == quizId))
        {
            throw new QuizAlreadySubmittedException();
        }

		var startTime = DateTime.UtcNow;

		if(startTime < quiz.StartsAt || startTime > quiz.EndsAt)
		{
			throw new QuizNotActiveException();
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
                Type = q.Type,
				Answers = [.. q.Answers.Select(a => new AnswerDto
				{
					Id = a.Id,
					Text = a.Text
				})]
			})]
		};
	}

	public async Task<QuizResultDto> SubmitQuiz(TokenTenantDTO tenant, string classId, string studentId, string quizId, List<QuizSubmissionAnswerDto> answers, string userId)
	{
		var quiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		if (resolvedClassId != quiz.ClassId)
		{
			throw new InvalidTenantException();
		}

		var quizSession = await _quizRepository.GetQuizSession(quizId, studentId) ?? throw new InvalidOperationException();

		var currentTime = DateTime.UtcNow;

		if(currentTime < quizSession.StartTime || currentTime > quizSession.EndTime.AddMinutes(2))
		{
			throw new InvalidOperationException();
		}

		var uuid = Guid.NewGuid().ToString();
		int totalScore = 0;
		List<QuizSubmissionAnswer> submissionAnswers = [];
		bool needsManualGrading = false;

		bool isAIAllowed = true;
		try {
		    await _planEnforcementService.CheckAIQuizFeatureAsync(tenant.Id);
		} catch (PlanLimitReachedException) {
		    isAIAllowed = false;
		}

		foreach (var answer in answers)
		{
			var question = quiz.Questions.FirstOrDefault(q => q.Id == answer.QuestionId);
			if (question == null) continue;

			int? pointsAwarded = null;

			if (question.Type == QuestionType.Written)
			{
				if (quiz.AutoGrade && isAIAllowed && !string.IsNullOrEmpty(question.ModelAnswer) && !string.IsNullOrEmpty(answer.WrittenAnswer))
				{
					pointsAwarded = await _aiProvider.GradeWrittenAnswerAsync(question.Title, question.ModelAnswer, answer.WrittenAnswer, question.Points);
					totalScore += pointsAwarded.Value;
				}
				else
				{
					needsManualGrading = true;
				}
			}
			else
			{
				if (answer.SelectedAnswerIndex == question.CorrectAnswerIndex)
				{
					pointsAwarded = question.Points;
					totalScore += question.Points;
				}
				else
				{
					pointsAwarded = 0;
				}
			}

			submissionAnswers.Add(new QuizSubmissionAnswer
			{
				Id = Guid.NewGuid().ToString(),
				QuestionId = answer.QuestionId,
				SelectedAnswerIndex = answer.SelectedAnswerIndex,
				WrittenAnswer = answer.WrittenAnswer,
				PointsAwarded = pointsAwarded
			});
		}

		var submission = new QuizSubmission
		{
			Id = uuid,
			QuizId = quizId,
			UserId = studentId,
			SubmittedAt = DateTime.UtcNow,
			TotalScore = totalScore,
			NeedsManualGrading = needsManualGrading,
			Answers = submissionAnswers
		};
		// Need to update AddQuizSubmission to accept the NeedsManualGrading if possible, but the method signature might need an update. Let's check.
		// Wait, _quizRepository.AddQuizSubmission signature in QuizService.cs line 290 is: 
		await _quizRepository.AddQuizSubmission(uuid, quizId, studentId, DateTime.UtcNow, totalScore, needsManualGrading, submissionAnswers);
		await _quizRepository.DeleteQuizSession(quizSession.Id);

        return new QuizResultDto
        {
            Score = quiz.ShowMarksAtEnd ? totalScore : null,
            TotalPoints = quiz.TotalPoints,
            NeedsManualGrading = needsManualGrading
        };
	}

    public async Task<QuizResultDto> GetQuizScore(TokenTenantDTO tenant, string classId, string studentId, string quizId, string userId)
    {
        var quiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
        var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

        if (resolvedClassId != quiz.ClassId)
        {
             throw new InvalidTenantException();
        }

        var submissions = await _quizRepository.GetStudentSubmissions(studentId, resolvedClassId);
        var submission = submissions.FirstOrDefault(s => s.QuizId == quizId);

        if (submission == null)
        {
             throw new QuizNotFoundException();
        }

        return new QuizResultDto
        {
            Score = quiz.ShowMarksAtEnd ? submission.TotalScore : null,
            TotalPoints = quiz.TotalPoints,
            NeedsManualGrading = submission.NeedsManualGrading
        };
    }

    public async Task DeleteQuiz(TokenTenantDTO tenant, string classId, string quizId, string userId)
    {
		var existingQuiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();

		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		if (resolvedClassId != existingQuiz.ClassId)
		{
			throw new InvalidTenantException();
		}

		await _quizRepository.DeleteQuiz(quizId);
    }

	public async Task<List<QuizSubmissionListItemDto>> GetSubmissionsForQuiz(TokenTenantDTO tenant, string classId, string quizId, string userId)
	{
		var quiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		if (resolvedClassId != quiz.ClassId)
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
			TotalScore = s.TotalScore,
			NeedsManualGrading = s.NeedsManualGrading
		}).ToList();
	}

	public async Task<QuizSubmissionDetailDto> GetSubmissionDetails(TokenTenantDTO tenant, string classId, string quizId, string submissionId, string userId)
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

		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);
		if (resolvedClassId != quiz.ClassId)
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
			NeedsManualGrading = submission.NeedsManualGrading,
			Answers = submission.Answers.Select(a => new QuizSubmissionAnswerDto
			{
				QuestionId = a.QuestionId,
				SelectedAnswerIndex = a.SelectedAnswerIndex,
				WrittenAnswer = a.WrittenAnswer,
				PointsAwarded = a.PointsAwarded
			}).ToList()
		};
	}

	public async Task<double> GetQuizAverageScore(TokenTenantDTO tenant, string classId, string quizId, string userId)
	{
		var quiz = await _quizRepository.GetQuizById(quizId) ?? throw new QuizNotFoundException();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		if (resolvedClassId != quiz.ClassId)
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
	
    public async Task<List<QuestionDto>> GenerateQuestionsAsync(GenerateQuestionsDto request, string tenantId)
    {
        await _planEnforcementService.CheckAIQuizFeatureAsync(tenantId);
        var questions = await _aiProvider.GenerateQuizQuestionsAsync(request.Prompt);
        return questions.Select(q => new QuestionDto
        {
            Id = Guid.NewGuid().ToString(),
            Title = q.Title,
            Type = q.Type,
            ModelAnswer = q.ModelAnswer,
            CorrectAnswerIndex = q.CorrectAnswerIndex,
            points = q.Points,
            Answers = q.Answers.Select(a => new AnswerDto
            {
                Id = Guid.NewGuid().ToString(),
                Text = a.Text
            }).ToList()
        }).ToList();
    }

	public async Task GradeSubmission(TokenTenantDTO tenant, string classId, string quizId, string submissionId, GradeSubmissionDto request, string userId)
	{
		var submission = await _quizRepository.GetSubmissionById(submissionId) ?? throw new QuizNotFoundException();
		var quiz = submission.Quiz ?? await _quizRepository.GetQuizById(submission.QuizId);

		if (quiz == null || submission.QuizId != quizId)
		{
			throw new QuizNotFoundException();
		}

		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);
		if (resolvedClassId != quiz.ClassId)
		{
			throw new InvalidTenantException();
		}

		foreach (var answer in submission.Answers)
		{
			if (request.Grades.TryGetValue(answer.QuestionId, out var newPoints))
			{
				var question = quiz.Questions.FirstOrDefault(q => q.Id == answer.QuestionId);
				if (question != null && (newPoints < 0 || newPoints > question.Points))
				{
					throw new OutOfRangeException();
				}
				answer.PointsAwarded = newPoints;
			}
		}

		submission.TotalScore = submission.Answers.Sum(a => a.PointsAwarded ?? 0);
		submission.NeedsManualGrading = false; // Mark as graded once the educator updates it

		await _quizRepository.UpdateSubmission(submission);
	}
}
