using BenchmarkDotNet.Attributes;
using BenchmarkDotNet.Running;
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Interfaces;
using Moq;
using Application.DTOs.Tenant;
using System.Collections.Generic;
using System.Threading.Tasks;

public class AssignmentServiceBenchmark
{
    private AssignmentService _service = null!;
    private Mock<IAssignmentRepository> _mockAssignmentRepo = null!;
    private Mock<IClassRepository> _mockClassRepo = null!;
    private Mock<IFcmTokenRepository> _mockFcmRepo = null!;
    private Mock<IUserRepository> _mockUserRepo = null!;
    private Mock<INotificationProvider> _mockNotificationProvider = null!;
    private Mock<IS3Storage> _mockS3Storage = null!;

    private TokenTenantDTO _tenant = null!;
    private string _classId = "class1";
    private string _userId = "user1";

    [Params(10, 100, 1000)]
    public int AssignmentCount { get; set; }

    [GlobalSetup]
    public void Setup()
    {
        _mockAssignmentRepo = new Mock<IAssignmentRepository>();
        _mockClassRepo = new Mock<IClassRepository>();
        _mockFcmRepo = new Mock<IFcmTokenRepository>();
        _mockUserRepo = new Mock<IUserRepository>();
        _mockNotificationProvider = new Mock<INotificationProvider>();
        _mockS3Storage = new Mock<IS3Storage>();

        _service = new AssignmentService(
            _mockAssignmentRepo.Object,
            _mockClassRepo.Object,
            _mockFcmRepo.Object,
            _mockUserRepo.Object,
            _mockNotificationProvider.Object,
            _mockS3Storage.Object
        );

        _tenant = new TokenTenantDTO { Id = "tenant1", Type = TenantType.ORGANIZATION };

        var testUser = new User(_userId, "User", "test@test.com", "pass", UserType.STUDENT, _tenant.Id, System.DateTime.UtcNow, [])
        {
            Tenant = new Tenant(_tenant.Id, "Tenant", TenantType.ORGANIZATION),
            Classes = new List<Class> { new Class(_classId, "Class Name", _tenant.Id) }
        };
        _mockUserRepo.Setup(r => r.GetUserById(_userId)).ReturnsAsync(testUser);

        _mockClassRepo.Setup(r => r.GetAllClassesByTenantId(_tenant.Id)).ReturnsAsync([new Class(_classId, "Class Name", _tenant.Id)]);

        var assignments = new List<Assignment>();
        var submissions = new List<AssignmentSubmission>();
        for (int i = 0; i < AssignmentCount; i++)
        {
            var assignment = new Assignment($"Assignment {i}", "Desc", System.DateTime.UtcNow, 100, System.DateTime.UtcNow.AddDays(7), _classId, "author1", true)
            {
                Id = $"assignment{i}",
                Author = new User { Name = "Author Name" }
            };
            assignments.Add(assignment);

            if (i % 2 == 0)
            {
                var submission = new AssignmentSubmission($"sub{i}", "hash", System.DateTime.UtcNow, AssignmentSubmissionFileStatus.SUBMITTED, _userId, assignment.Id, 90);
                submissions.Add(submission);
            }
        }

        _mockAssignmentRepo.Setup(r => r.GetAssignmentsByClassId(_classId)).ReturnsAsync(assignments);
        _mockAssignmentRepo.Setup(r => r.GetSubmissionsForAssignmentsByUser(It.IsAny<List<string>>(), _userId)).ReturnsAsync(submissions);
    }

    [Benchmark]
    public async Task GetAssignments()
    {
        await _service.GetAssignments(_tenant, _classId, UserType.STUDENT, _userId);
    }
}

public class Program
{
    static void Main(string[] args)
    {
        BenchmarkRunner.Run<AssignmentServiceBenchmark>();
    }
}
