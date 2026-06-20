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
			EndsAt = q.EndsAt.ToUniversalTime()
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
					Type = q.Type,
					ModelAnswer = q.ModelAnswer,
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

		if (request.StartsAt.HasValue && request.EndsAt.HasValue && (request.StartsAt < DateTime.UtcNow || request.EndsAt <= request.StartsAt))
		{
			throw new InvalidOperationException();
		}

			await _quizRepository.CreateQuiz(uuid, title, isPublished, educatorId, startsAt, endsAt, TimeLimitInMinutes, request.AiGradingMode, resolvedClassId, questions);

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
        var newIsPublished = string.IsNullOrEmpty(request.IsPublished.ToString()) ?existingQuiz.IsPublished : request.IsPublished;
        var newTimeLimit = string.IsNullOrEmpty(request.TimeLimitInMinutes.ToString()) ? existingQuiz.TimeLimitInMinutes : request.TimeLimitInMinutes;
		var newStartsAt = request.StartsAt ?? existingQuiz.StartsAt;
		var newEndsAt = request.EndsAt ?? existingQuiz.EndsAt;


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
                Type = question.Type,
                ModelAnswer = question.ModelAnswer,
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

        await _quizRepository.UpdateQuiz(existingQuiz.Id , newTitle, newIsPublished, newStartsAt, newEndsAt, newTimeLimit, request.AiGradingMode, newQuestions);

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
		List<QuizSubmissionAnswer> submissionAnswers = [];
		var aiGradingRequests = new List<AIGradingRequest>();

		foreach (var answer in answers)
		{
			var question = quiz.Questions.FirstOrDefault(q => q.Id == answer.QuestionId);
			if (question == null) continue;

			int score = 0;
			bool isGraded = true;


			if (question.Type == QuestionType.MultipleChoice)
			{
				if (answer.SelectedAnswerIndex == question.CorrectAnswerIndex)
				{
					score = question.Points;
				}
			}
			else if (question.Type == QuestionType.Written)
			{
				isGraded = false; // Initially false, will update if Auto graded

				if (!string.IsNullOrWhiteSpace(question.ModelAnswer) && (quiz.AiGradingMode == AiGradingMode.Auto || quiz.AiGradingMode == AiGradingMode.ReviewFirst))
				{
					aiGradingRequests.Add(new AIGradingRequest
					{
						AnswerId = answer.QuestionId, // Using QuestionId as a temporary link
						QuestionTitle = question.Title,
						ModelAnswer = question.ModelAnswer,
						StudentAnswer = answer.WrittenAnswer ?? "",
						MaxPoints = question.Points
					});
				}
			}

			submissionAnswers.Add(new QuizSubmissionAnswer(
				Guid.NewGuid().ToString(),
				uuid,
				answer.QuestionId,
				answer.SelectedAnswerIndex,
				answer.WrittenAnswer,
				score,
				isGraded
			));
		}

		if (aiGradingRequests.Any())
		{
			try
			{
				var aiResults = await _aiProvider.EvaluateWrittenAnswersAsync(aiGradingRequests);
				foreach (var result in aiResults)
				{
					var submissionAnswer = submissionAnswers.FirstOrDefault(a => a.QuestionId == result.AnswerId);
					if (submissionAnswer != null)
					{
						submissionAnswer.AiSuggestedScore = result.SuggestedScore;
						if (quiz.AiGradingMode == AiGradingMode.Auto)
						{
							submissionAnswer.Score = result.SuggestedScore;
							submissionAnswer.IsGraded = true;
						}
					}
				}
			}
			catch
			{
				// In case AI grading fails, fallback to pending manual review
				foreach (var req in aiGradingRequests)
				{
					var submissionAnswer = submissionAnswers.FirstOrDefault(a => a.QuestionId == req.AnswerId);
					if (submissionAnswer != null)
					{
						submissionAnswer.IsGraded = false;
					}
				}
			}
		}

		int totalScore = submissionAnswers.Where(a => a.IsGraded).Sum(a => a.Score);

		await _quizRepository.AddQuizSubmission(uuid, quizId, studentId, DateTime.UtcNow, totalScore, submissionAnswers);
		await _quizRepository.DeleteQuizSession(quizSession.Id);

        return new QuizResultDto
        {
            Score = totalScore,
            TotalPoints = quiz.TotalPoints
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
            Score = submission.TotalScore,
            TotalPoints = quiz.TotalPoints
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
			TotalScore = s.TotalScore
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
			Answers = submission.Answers.Select(a => new QuizSubmissionAnswerDto
			{
				QuestionId = a.QuestionId,
				SelectedAnswerIndex = a.SelectedAnswerIndex ?? -1,
				WrittenAnswer = a.WrittenAnswer,
				Score = a.Score,
				AiSuggestedScore = a.AiSuggestedScore,
				IsGraded = a.IsGraded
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
	
	public async Task GradeSubmissionAnswer(TokenTenantDTO tenant, string classId, string quizId, string submissionId, string answerId, GradeSubmissionAnswerDto request, string userId)
	{
		var submission = await _quizRepository.GetSubmissionById(submissionId) ?? throw new QuizNotFoundException();
		if (submission.QuizId != quizId) throw new QuizNotFoundException();

		var quiz = submission.Quiz ?? await _quizRepository.GetQuizById(submission.QuizId);
		if (quiz == null) throw new QuizNotFoundException();

		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);
		if (resolvedClassId != quiz.ClassId) throw new InvalidTenantException();

		var answer = submission.Answers.FirstOrDefault(a => a.QuestionId == answerId);
		if (answer == null) throw new InvalidOperationException();

		var question = quiz.Questions.FirstOrDefault(q => q.Id == answerId);
		if (question == null) throw new InvalidOperationException();

		if (request.Score < 0 || request.Score > question.Points)
		{
			throw new OutOfRangeException();
		}

		await _quizRepository.UpdateQuizSubmissionAnswerGrade(answer.Id, request.Score, true);

		// Update the locally tracked entity to ensure the recalculation is accurate
		answer.Score = request.Score;
		answer.IsGraded = true;

		// Recalculate total score
		int newTotalScore = submission.Answers.Where(a => a.IsGraded).Sum(a => a.Score);
		await _quizRepository.UpdateQuizSubmissionTotalScore(submissionId, newTotalScore);
	}

    public async Task<List<QuestionDto>> GenerateQuestionsAsync(GenerateQuestionsDto request, string tenantId)
    {
        await _planEnforcementService.CheckAIQuizFeatureAsync(tenantId);
        var questions = await _aiProvider.GenerateQuizQuestionsAsync(request.Prompt);
        return questions.Select(q => new QuestionDto
        {
            Id = Guid.NewGuid().ToString(),
            Title = q.Title,
            CorrectAnswerIndex = q.CorrectAnswerIndex,
            points = q.Points,
            Answers = q.Answers.Select(a => new AnswerDto
            {
                Id = Guid.NewGuid().ToString(),
                Text = a.Text
            }).ToList()
        }).ToList();
    }
}
