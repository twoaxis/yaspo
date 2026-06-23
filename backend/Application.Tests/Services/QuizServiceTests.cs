using Application.DTOs.Quiz;
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Application.DTOs.Tenant;
using Domain.Interfaces;
using Moq;

namespace Application.Tests.Services;

public class QuizServiceTests
{
    private readonly Mock<IQuizRepository> _mockQuizRepository = new();
    private readonly Mock<IClassRepository> _mockClassRepository = new();
    private readonly Mock<IUserRepository> _mockUserRepository = new();
    private readonly QuizService _quizService;

    public QuizServiceTests()
    {
        _quizService = new QuizService(_mockQuizRepository.Object, _mockClassRepository.Object, _mockUserRepository.Object, null, new Mock<IPlanEnforcementService>().Object);
    }

    [Fact]
    public async Task GetAllQuizzes_ShouldReturnQuizzes()
    {
        string tenantId = "tenant";
        string classId = "class";
        string userId = "user";
        var quizzes = new List<Quiz>
        {
            new Quiz { Id = "q1", Title = "Quiz 1", ClassId = classId }
        };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetAllQuizzes(classId)).ReturnsAsync(quizzes);
        _mockQuizRepository.Setup(r => r.GetStudentSubmissions(It.IsAny<string>(), classId)).ReturnsAsync(new List<QuizSubmission>());

        var result = await _quizService.GetAllQuizzes(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", UserType.STAFF, userId);

        Assert.Single(result);
        Assert.Equal("Quiz 1", result.First().Title);
        Assert.Null(result.First().HasTaken);
    }

    [Fact]
    public async Task GetAllQuizzes_WithStudentId_ShouldReturnHasTaken()
    {
        string tenantId = "tenant";
        string classId = "class";
        string studentId = "student1";
        var quizzes = new List<Quiz>
        {
            new Quiz { Id = "q1", Title = "Quiz 1", ClassId = classId },
            new Quiz { Id = "q2", Title = "Quiz 2", ClassId = classId }
        };
        var submissions = new List<QuizSubmission>
        {
            new QuizSubmission { QuizId = "q1", UserId = studentId }
        };

        var testUser = new User(studentId, "User", "test@test.com", "pass", UserType.STUDENT, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(studentId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetAllQuizzes(classId)).ReturnsAsync(quizzes);
        _mockQuizRepository.Setup(r => r.GetStudentSubmissions(It.IsAny<string>(), classId)).ReturnsAsync(new List<QuizSubmission>());
        _mockQuizRepository.Setup(r => r.GetStudentSubmissions(studentId, classId)).ReturnsAsync(submissions);

        var result = await _quizService.GetAllQuizzes(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", UserType.STUDENT, studentId);

        Assert.Equal(2, result.Count);
        var q1 = result.First(q => q.Id == "q1");
        var q2 = result.First(q => q.Id == "q2");

        Assert.True(q1.HasTaken);
        Assert.False(q2.HasTaken);
    }

    [Fact]
    public async Task GetQuizById_ShouldReturnQuiz()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string userId = "user";
        var quiz = new Quiz { Id = quizId, Title = "Quiz 1", ClassId = classId };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId, classId)).ReturnsAsync(quiz);

        var result = await _quizService.GetQuizById(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, userId);

        Assert.NotNull(result);
        Assert.Equal("Quiz 1", result.Title);
    }

    [Fact]
    public async Task GetQuizById_ShouldThrowIfNotFound()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string userId = "user";

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId, classId)).ReturnsAsync((Quiz?)null);

        await Assert.ThrowsAsync<QuizNotFoundException>(() => _quizService.GetQuizById(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, userId));
    }

    [Fact]
    public async Task CreateQuiz_ShouldCreate()
    {
        string tenantId = "tenant";
        string classId = "class";
        string educatorId = "educator";
        var request = new QuizRequestDto
        {
            Title = "New Quiz",
            TimeLimitInMinutes = 60,
            Questions = []
        };

        var testUser = new User(educatorId, "Educator", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(educatorId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));

        var uuid = await _quizService.CreateQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", educatorId, request, educatorId);

        _mockQuizRepository.Verify(r => r.CreateQuiz(
            It.IsAny<string>(),
            "New Quiz",
            It.IsAny<bool>(),
            educatorId,
            It.IsAny<DateTime>(),
            It.IsAny<DateTime>(),
            60,
            classId,
            It.IsAny<ICollection<Question>>(),
            It.IsAny<bool>(),
            It.IsAny<bool>()),
            Times.Once);
        Assert.NotNull(uuid);
    }

    [Fact]
    public async Task CreateQuiz_ShouldThrowIfTimeLimitInvalid()
    {
        var request = new QuizRequestDto { TimeLimitInMinutes = 0 };
        await Assert.ThrowsAsync<OutOfRangeException>(() => _quizService.CreateQuiz(new TokenTenantDTO { Id = "tenant", Type = TenantType.SINGLE_CLASS }, "single", "educator", request, "educator"));
    }

	[Fact]
	public async Task CreateQuiz_ShouldThrowIfDatesInvalid()
	{
        string tenantId = "tenant";
        string classId = "classId";
        string userId = "educator";
        
        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
		var request = new QuizRequestDto { TimeLimitInMinutes = 60, StartsAt = DateTime.UtcNow, EndsAt = DateTime.UtcNow.AddMinutes(-1) };
		await Assert.ThrowsAsync<InvalidOperationException>(() => _quizService.CreateQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", userId, request, userId));

	}

	    [Fact]
    public async Task UpdateQuiz_ShouldUpdate()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string userId = "user";
        var quiz = new Quiz { Id = quizId, Title = "Old Title", ClassId = classId, IsPublished = false, Questions = [new Question()] };
        var request = new UpdateQuizRequestDto
        {
            Title = "New Title",
            TimeLimitInMinutes = 60,
            Questions = []
        };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        await _quizService.UpdateQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, request, userId);

        _mockQuizRepository.Verify(r => r.UpdateQuiz(
            quizId,
            "New Title",
            It.IsAny<bool>(),
            It.IsAny<DateTime>(),
            It.IsAny<DateTime>(),
            60,
            It.IsAny<ICollection<Question>>(),
            It.IsAny<bool>(),
            It.IsAny<bool>()),
            Times.Once);
    }

    [Fact]
    public async Task UpdateQuiz_ShouldThrowIfTenantMismatch()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string userId = "user";
        var quiz = new Quiz { Id = quizId, Title = "Old Title", ClassId = "otherClass" };
        var request = new UpdateQuizRequestDto { };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        await Assert.ThrowsAsync<InvalidTenantException>(() => _quizService.UpdateQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, request, userId));
    }

    [Fact]
    public async Task UpdateQuiz_ShouldThrowIfPublished()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string userId = "user";
        var quiz = new Quiz { Id = quizId, ClassId = classId, IsPublished = true };
        var request = new UpdateQuizRequestDto { };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        await Assert.ThrowsAsync<InvalidOperationException>(() => _quizService.UpdateQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, request, userId));
    }

    [Fact]
    public async Task StartQuiz_ShouldStart()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string studentId = "s1";
        var quiz = new Quiz
        {
            Id = quizId,
            Title = "Quiz 1",
            ClassId = classId,
            StartsAt = DateTime.UtcNow.AddHours(-1),
            EndsAt = DateTime.UtcNow.AddHours(1),
            TimeLimitInMinutes = 60
        };

        var testUser = new User(studentId, "Student", "test@test.com", "pass", UserType.STUDENT, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(studentId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetStudentSubmissions(studentId, classId)).ReturnsAsync([]);

        var result = await _quizService.StartQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", studentId, quizId, studentId);

        Assert.NotNull(result);
        _mockQuizRepository.Verify(r => r.AddQuizSubmission(It.IsAny<string>(), quizId, studentId, It.IsAny<DateTime>(), It.IsAny<DateTime>()), Times.Once);
    }

    [Fact]
    public async Task StartQuiz_ShouldThrowIfTooEarly()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string studentId = "student";
        var quiz = new Quiz
        {
            Id = quizId,
            ClassId = classId,
            StartsAt = DateTime.UtcNow.AddHours(1), // Starts in future
            EndsAt = DateTime.UtcNow.AddHours(2)
        };

        var testUser = new User(studentId, "Student", "test@test.com", "pass", UserType.STUDENT, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(studentId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetStudentSubmissions(studentId, classId)).ReturnsAsync([]);

        await Assert.ThrowsAsync<QuizNotActiveException>(() => _quizService.StartQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", studentId, quizId, studentId));
    }

    [Fact]
    public async Task StartQuiz_ShouldThrowIfTooLate()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string studentId = "student";
        var quiz = new Quiz
        {
            Id = quizId,
            ClassId = classId,
            StartsAt = DateTime.UtcNow.AddHours(-2),
            EndsAt = DateTime.UtcNow.AddHours(-1) // Ended in past
        };

        var testUser = new User(studentId, "Student", "test@test.com", "pass", UserType.STUDENT, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(studentId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetStudentSubmissions(studentId, classId)).ReturnsAsync([]);

        await Assert.ThrowsAsync<QuizNotActiveException>(() => _quizService.StartQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", studentId, quizId, studentId));
    }

    [Fact]
    public async Task StartQuiz_ShouldThrowIfAlreadyTaken()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string studentId = "s1";
        var quiz = new Quiz { Id = quizId, ClassId = classId };
        var submissions = new List<QuizSubmission>
        {
            new QuizSubmission { QuizId = quizId, UserId = studentId }
        };

        var testUser = new User(studentId, "Student", "test@test.com", "pass", UserType.STUDENT, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(studentId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetStudentSubmissions(studentId, classId)).ReturnsAsync(submissions);

        var exception = await Assert.ThrowsAsync<QuizAlreadySubmittedException>(() => _quizService.StartQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", studentId, quizId, studentId));
        // Expecting default message or empty because we removed the specific message in service
    }

    [Fact]
    public async Task SubmitQuiz_ShouldSubmit()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string studentId = "s1";
        var question = new Question { Id = "q1", Points = 10, CorrectAnswerIndex = 0 };
        var quiz = new Quiz
        {
            Id = quizId,
            Title = "Quiz 1",
            ClassId = classId,
            Questions = [question]
        };
        var session = new QuizSession
        {
            Id = "session1",
            QuizId = quizId,
            UserId = studentId,
            StartTime = DateTime.UtcNow.AddMinutes(-30),
            EndTime = DateTime.UtcNow.AddMinutes(30)
        };

        var testUser = new User(studentId, "Student", "test@test.com", "pass", UserType.STUDENT, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(studentId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetQuizSession(quizId, studentId)).ReturnsAsync(session);

        var result = await _quizService.SubmitQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", studentId, quizId, [
            new QuizSubmissionAnswerDto { QuestionId = "q1", SelectedAnswerIndex = 0 }
        ], studentId);

        _mockQuizRepository.Verify(r => r.AddQuizSubmission(It.IsAny<string>(), quizId, studentId, It.IsAny<DateTime>(), It.IsAny<int>(), It.IsAny<bool>(), It.IsAny<List<QuizSubmissionAnswer>>()), Times.Once);
        _mockQuizRepository.Verify(r => r.DeleteQuizSession(session.Id), Times.Once);

        Assert.Equal(10, result.Score);
        Assert.Equal(10, result.TotalPoints);
    }

    [Fact]
    public async Task SubmitQuiz_ShouldThrowIfSessionExpired()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string studentId = "student";
        var quiz = new Quiz { Id = quizId, ClassId = classId };
        var session = new QuizSession
        {
            Id = "session1",
            StartTime = DateTime.UtcNow.AddHours(-2),
            EndTime = DateTime.UtcNow.AddHours(-1) // Ended
        };

        var testUser = new User(studentId, "Student", "test@test.com", "pass", UserType.STUDENT, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(studentId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetQuizSession(quizId, studentId)).ReturnsAsync(session);

        await Assert.ThrowsAsync<InvalidOperationException>(() => _quizService.SubmitQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", studentId, quizId, [], studentId));
    }

    [Fact]
    public async Task GetQuizScore_ShouldReturnScore()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string studentId = "s1";
        var quiz = new Quiz { Id = quizId, ClassId = classId, Questions = [new Question { Points = 10 }] };
        var submissions = new List<QuizSubmission>
        {
            new QuizSubmission { QuizId = quizId, UserId = studentId, TotalScore = 8 }
        };

        var testUser = new User(studentId, "Student", "test@test.com", "pass", UserType.STUDENT, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(studentId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetStudentSubmissions(studentId, classId)).ReturnsAsync(submissions);

        var result = await _quizService.GetQuizScore(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", studentId, quizId, studentId);

        Assert.Equal(8, result.Score);
        Assert.Equal(10, result.TotalPoints);
    }

     [Fact]
    public async Task GetQuizScore_ShouldThrowIfNotFound()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string studentId = "s1";
        var quiz = new Quiz { Id = quizId, ClassId = classId };

        var testUser = new User(studentId, "Student", "test@test.com", "pass", UserType.STUDENT, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(studentId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetStudentSubmissions(studentId, classId)).ReturnsAsync([]);

        await Assert.ThrowsAsync<QuizNotFoundException>(() => _quizService.GetQuizScore(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", studentId, quizId, studentId));
    }

    [Fact]
    public async Task DeleteQuiz_ShouldDelete()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string userId = "user";
        var quiz = new Quiz { Id = quizId, Title = "Quiz 1", ClassId = classId };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        await _quizService.DeleteQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, userId);

        _mockQuizRepository.Verify(r => r.DeleteQuiz(quizId), Times.Once);
    }

    [Fact]
    public async Task GetSubmissionsForQuiz_ShouldReturnSubmissions()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string userId = "user";
        var quiz = new Quiz { Id = quizId, ClassId = classId };
        var submissions = new List<QuizSubmission>
        {
            new QuizSubmission { Id = "s1", QuizId = quizId, UserId = "u1", User = new User { Name = "Student 1" }, TotalScore = 10 },
            new QuizSubmission { Id = "s2", QuizId = quizId, UserId = "u2", User = new User { Name = "Student 2" }, TotalScore = 8 }
        };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetQuizSubmissions(quizId)).ReturnsAsync(submissions);

        var result = await _quizService.GetSubmissionsForQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, userId);

        Assert.Equal(2, result.Count);
        Assert.Equal("Student 1", result.First(s => s.Id == "s1").StudentName);
        Assert.Equal(10, result.First(s => s.Id == "s1").TotalScore);
    }

    [Fact]
    public async Task GetSubmissionsForQuiz_ShouldThrowIfTenantMismatch()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string userId = "user";
        var quiz = new Quiz { Id = quizId, ClassId = "otherClass" };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        await Assert.ThrowsAsync<InvalidTenantException>(() => _quizService.GetSubmissionsForQuiz(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, userId));
    }

    [Fact]
    public async Task GetSubmissionDetails_ShouldReturnDetails()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string submissionId = "s1";
        string userId = "user";
        var quiz = new Quiz { Id = quizId, ClassId = classId };
        var submission = new QuizSubmission
        {
            Id = submissionId,
            QuizId = quizId,
            UserId = "u1",
            User = new User { Name = "Student 1" },
            TotalScore = 10,
            Answers = [new QuizSubmissionAnswer { QuestionId = "q1", SelectedAnswerIndex = 1 }],
            Quiz = quiz
        };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetSubmissionById(submissionId)).ReturnsAsync(submission);

        var result = await _quizService.GetSubmissionDetails(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, submissionId, userId);

        Assert.NotNull(result);
        Assert.Equal(submissionId, result.Id);
        Assert.Equal("Student 1", result.StudentName);
        Assert.Single(result.Answers);
        Assert.Equal("q1", result.Answers.First().QuestionId);
    }

    [Fact]
    public async Task GetSubmissionDetails_ShouldThrowIfNotFound()
    {
        string submissionId = "s1";
        string quizId = "q1";
        _mockQuizRepository.Setup(r => r.GetSubmissionById(submissionId)).ReturnsAsync((QuizSubmission?)null);

        await Assert.ThrowsAsync<QuizNotFoundException>(() => _quizService.GetSubmissionDetails(new TokenTenantDTO { Id = "tenant", Type = TenantType.SINGLE_CLASS }, "single", quizId, submissionId, "user"));
    }

    [Fact]
    public async Task GetSubmissionDetails_ShouldThrowIfQuizIdMismatch()
    {
        string tenantId = "tenant";
        string quizId = "q1";
        string otherQuizId = "q2";
        string submissionId = "s1";
        string userId = "user";
        var submission = new QuizSubmission
        {
            Id = submissionId,
            QuizId = otherQuizId
        };

        _mockQuizRepository.Setup(r => r.GetSubmissionById(submissionId)).ReturnsAsync(submission);

        await Assert.ThrowsAsync<QuizNotFoundException>(() => _quizService.GetSubmissionDetails(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, submissionId, userId));
    }

    [Fact]
    public async Task GetQuizAverageScore_ShouldReturnAverage()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string userId = "user";
        var quiz = new Quiz { Id = quizId, ClassId = classId };
        var submissions = new List<QuizSubmission>
        {
            new QuizSubmission { TotalScore = 10 },
            new QuizSubmission { TotalScore = 20 }
        };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetQuizSubmissions(quizId)).ReturnsAsync(submissions);

        var result = await _quizService.GetQuizAverageScore(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, userId);

        Assert.Equal(15, result);
    }

    [Fact]
    public async Task GetQuizAverageScore_ShouldReturnZeroIfNoSubmissions()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string userId = "user";
        var quiz = new Quiz { Id = quizId, ClassId = classId };

        var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        {
            Tenant = new Tenant(tenantId, "Tenant", TenantType.SINGLE_CLASS),
            Classes = new List<Class> { new Class(classId, "Class Name", tenantId) }
        };
        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetQuizSubmissions(quizId)).ReturnsAsync([]);

        var result = await _quizService.GetQuizAverageScore(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", quizId, userId);

        Assert.Equal(0, result);
    }
}
