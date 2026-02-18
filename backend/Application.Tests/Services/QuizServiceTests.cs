using Application.DTOs.Quiz;
using Application.Services;
using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;
using Moq;

namespace Application.Tests.Services;

public class QuizServiceTests
{
    private readonly Mock<IQuizRepository> _mockQuizRepository = new();
    private readonly Mock<IClassRepository> _mockClassRepository = new();
    private readonly QuizService _quizService;

    public QuizServiceTests()
    {
        _quizService = new QuizService(_mockQuizRepository.Object, _mockClassRepository.Object);
    }

    [Fact]
    public async Task GetAllQuizzes_ShouldReturnQuizzes()
    {
        string tenantId = "tenant";
        string classId = "class";
        var quizzes = new List<Quiz>
        {
            new Quiz { Id = "q1", Title = "Quiz 1", ClassId = classId }
        };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetAllQuizzes(classId)).ReturnsAsync(quizzes);

        var result = await _quizService.GetAllQuizzes(tenantId);

        Assert.Single(result);
        Assert.Equal("Quiz 1", result.First().Title);
    }

    [Fact]
    public async Task GetQuizById_ShouldReturnQuiz()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        var quiz = new Quiz { Id = quizId, Title = "Quiz 1", ClassId = classId };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId, classId)).ReturnsAsync(quiz);

        var result = await _quizService.GetQuizById(quizId, tenantId);

        Assert.NotNull(result);
        Assert.Equal("Quiz 1", result.Title);
    }

    [Fact]
    public async Task GetQuizById_ShouldThrowIfNotFound()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId, classId)).ReturnsAsync((Quiz?)null);

        await Assert.ThrowsAsync<QuizNotFoundException>(() => _quizService.GetQuizById(quizId, tenantId));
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

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);

        var uuid = await _quizService.CreateQuiz(tenantId, educatorId, request);

        _mockQuizRepository.Verify(r => r.CreateQuiz(
            It.IsAny<string>(),
            "New Quiz",
            It.IsAny<bool>(),
            educatorId,
            It.IsAny<DateTime>(),
            It.IsAny<DateTime>(),
            60,
            classId,
            It.IsAny<ICollection<Question>>()),
            Times.Once);
        Assert.NotNull(uuid);
    }

    [Fact]
    public async Task CreateQuiz_ShouldThrowIfTimeLimitInvalid()
    {
        var request = new QuizRequestDto { TimeLimitInMinutes = 0 };
        await Assert.ThrowsAsync<OutOfRangeException>(() => _quizService.CreateQuiz("tenant", "educator", request));
    }

    [Fact]
    public async Task CreateQuiz_ShouldThrowIfDatesInvalid()
    {
        var request = new QuizRequestDto { TimeLimitInMinutes = 60, StartsAt = DateTime.UtcNow, EndsAt = DateTime.UtcNow.AddMinutes(-1) };
        await Assert.ThrowsAsync<InvalidOperationException>(() => _quizService.CreateQuiz("tenant", "educator", request));
    }

    [Fact]
    public async Task UpdateQuiz_ShouldUpdate()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        var quiz = new Quiz { Id = quizId, Title = "Old Title", ClassId = classId, IsPublished = false, Questions = [new Question()] };
        var request = new UpdateQuizRequestDto
        {
            Title = "New Title",
            TimeLimitInMinutes = 60,
            Questions = []
        };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        await _quizService.UpdateQuiz(tenantId, quizId, request);

        _mockQuizRepository.Verify(r => r.UpdateQuiz(
            quizId,
            "New Title",
            It.IsAny<bool>(),
            It.IsAny<DateTime>(),
            It.IsAny<DateTime>(),
            60,
            It.IsAny<ICollection<Question>>()),
            Times.Once);
    }

    [Fact]
    public async Task UpdateQuiz_ShouldThrowIfTenantMismatch()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        var quiz = new Quiz { Id = quizId, Title = "Old Title", ClassId = "otherClass" };
        var request = new UpdateQuizRequestDto { };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        await Assert.ThrowsAsync<InvalidTenantException>(() => _quizService.UpdateQuiz(tenantId, quizId, request));
    }

    [Fact]
    public async Task UpdateQuiz_ShouldThrowIfPublished()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        var quiz = new Quiz { Id = quizId, ClassId = classId, IsPublished = true };
        var request = new UpdateQuizRequestDto { };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        await Assert.ThrowsAsync<InvalidOperationException>(() => _quizService.UpdateQuiz(tenantId, quizId, request));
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

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        var result = await _quizService.StartQuiz(tenantId, studentId, quizId);

        Assert.NotNull(result);
        _mockQuizRepository.Verify(r => r.AddQuizSubmission(It.IsAny<string>(), quizId, studentId, It.IsAny<DateTime>(), It.IsAny<DateTime>()), Times.Once);
    }

    [Fact]
    public async Task StartQuiz_ShouldThrowIfTooEarly()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        var quiz = new Quiz
        {
            Id = quizId,
            ClassId = classId,
            StartsAt = DateTime.UtcNow.AddHours(1), // Starts in future
            EndsAt = DateTime.UtcNow.AddHours(2)
        };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        await Assert.ThrowsAsync<InvalidOperationException>(() => _quizService.StartQuiz(tenantId, "student", quizId));
    }

    [Fact]
    public async Task SubmitQuiz_ShouldSubmit()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        string studentId = "s1";
        var quiz = new Quiz
        {
            Id = quizId,
            Title = "Quiz 1",
            ClassId = classId
        };
        var session = new QuizSession
        {
            Id = "session1",
            QuizId = quizId,
            UserId = studentId,
            StartTime = DateTime.UtcNow.AddMinutes(-30),
            EndTime = DateTime.UtcNow.AddMinutes(30)
        };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetQuizSession(quizId, studentId)).ReturnsAsync(session);

        await _quizService.SubmitQuiz(tenantId, studentId, quizId, []);

        _mockQuizRepository.Verify(r => r.AddQuizSubmission(It.IsAny<string>(), quizId, studentId, It.IsAny<DateTime>(), It.IsAny<int>(), It.IsAny<List<QuizSubmissionAnswer>>()), Times.Once);
        _mockQuizRepository.Verify(r => r.DeleteQuizSession(session.Id), Times.Once);
    }

    [Fact]
    public async Task SubmitQuiz_ShouldThrowIfSessionExpired()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        var quiz = new Quiz { Id = quizId, ClassId = classId };
        var session = new QuizSession
        {
            Id = "session1",
            StartTime = DateTime.UtcNow.AddHours(-2),
            EndTime = DateTime.UtcNow.AddHours(-1) // Ended
        };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);
        _mockQuizRepository.Setup(r => r.GetQuizSession(quizId, "student")).ReturnsAsync(session);

        await Assert.ThrowsAsync<InvalidOperationException>(() => _quizService.SubmitQuiz(tenantId, "student", quizId, []));
    }

    [Fact]
    public async Task DeleteQuiz_ShouldDelete()
    {
        string tenantId = "tenant";
        string classId = "class";
        string quizId = "q1";
        var quiz = new Quiz { Id = quizId, Title = "Quiz 1", ClassId = classId };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockQuizRepository.Setup(r => r.GetQuizById(quizId)).ReturnsAsync(quiz);

        await _quizService.DeleteQuiz(quizId, tenantId);

        _mockQuizRepository.Verify(r => r.DeleteQuiz(quizId), Times.Once);
    }
}
