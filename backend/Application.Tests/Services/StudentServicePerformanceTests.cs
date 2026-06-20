using Application.DTOs.Student;
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Interfaces;
using Moq;
using System.Diagnostics;
using Xunit;

namespace Application.Tests.Services;

public class StudentServicePerformanceTests
{
    private readonly Mock<IUserRepository> _mockUserRepository;
    private readonly Mock<IClassRepository> _mockClassRepository;
    private readonly Mock<IEmailProvider> _mockEmailProvider;
    private readonly Mock<IPlanEnforcementService> _mockPlanEnforcementService;
    private readonly StudentService _studentService;

    public StudentServicePerformanceTests()
    {
        _mockUserRepository = new Mock<IUserRepository>();
        var mockRefreshTokenRepository = new Mock<IRefreshTokenRepository>();
        _mockClassRepository = new Mock<IClassRepository>();
        _mockEmailProvider = new Mock<IEmailProvider>();
        _mockPlanEnforcementService = new Mock<IPlanEnforcementService>();

        _studentService = new StudentService(
            _mockUserRepository.Object,
            mockRefreshTokenRepository.Object,
            _mockClassRepository.Object,
            _mockEmailProvider.Object,
            _mockPlanEnforcementService.Object);
    }

    [Fact]
    public async Task AddStudents_PerformanceTest()
    {
        // Setup
        int numberOfStudents = 100;
        var testTenantId = "tenant_id";
        var testTenantName = "tenant_name";

        var newStudents = new List<AddStudentRequestDTO>();
        for (int i = 0; i < numberOfStudents; i++)
        {
            newStudents.Add(new AddStudentRequestDTO
            {
                Email = $"student{i}@example.com",
                Name = $"Student {i}",
                AutogeneratePassword = true,
                SendInstructions = false
            });
        }

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId))
            .ReturnsAsync(new List<Class>());

        // Mock GetUserByEmail to simulate DB latency
        _mockUserRepository.Setup(r => r.GetUserByEmail(It.IsAny<string>()))
            .ReturnsAsync((User?)null)
            .Callback(() => Thread.Sleep(1)); // 1ms simulated latency

        // Mock GetUsersByEmails to simulate DB latency for bulk query
        _mockUserRepository.Setup(r => r.GetUsersByEmails(It.IsAny<IEnumerable<string>>()))
            .ReturnsAsync(new List<User>())
            .Callback(() => Thread.Sleep(10)); // 10ms simulated latency for bulk query


        var sw = Stopwatch.StartNew();

        await _studentService.AddStudents(testTenantName, testTenantId, TenantType.ORGANIZATION, newStudents);

        sw.Stop();

        // Print elapsed time
        Console.WriteLine($"AddStudents with {numberOfStudents} students took {sw.ElapsedMilliseconds} ms");

        Assert.True(true); // Just to have a test that runs and outputs
    }
}
