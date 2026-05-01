using Application.DTOs.Assignment;
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Application.DTOs.Tenant;
using Domain.Interfaces;
using Moq;

namespace Application.Tests.Services;

public class AssignmentServiceTests
{
    private readonly Mock<IAssignmentRepository> _mockAssignmentRepository = new();
    private readonly Mock<IClassRepository> _mockClassRepository = new();
    private readonly Mock<IFcmTokenRepository> _mockFcmRepository = new();
    private readonly Mock<INotificationProvider> _mockNotificationProvider = new();
    private readonly Mock<IS3Storage> _mockS3Storage = new();

    private readonly AssignmentService _assignmentService;

    public AssignmentServiceTests()
    {
        _assignmentService = new AssignmentService(
            _mockAssignmentRepository.Object,
            _mockClassRepository.Object,
            _mockFcmRepository.Object,
            _mockNotificationProvider.Object,
            _mockS3Storage.Object
        );
    }

    [Fact]
    public async Task GetSingleClassAssignments_ShouldThrowIfInvalidClass()
    {
        string tenantId = "tenant";
        string classId = "class";
        string otherClassId = "otherClass";

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);

        await Assert.ThrowsAsync<InvalidClassException>(() => _assignmentService.GetSingleClassAssignments(new TokenTenantDTO { Id = tenantId, Type = TenantType.ORGANIZATION }, otherClassId, UserType.STUDENT, "user"));
    }

    [Fact]
    public async Task GetSingleClassAssignments_ShouldReturnAssignments()
    {
        string tenantId = "tenant";
        string classId = "class";
        string userId = "user";
        var assignments = new List<Assignment>
        {
            new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true)
            {
                Id = "id1",
                Author = new User("author", "Author Name", "email", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
            }
        };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignmentsByClassId(classId)).ReturnsAsync(assignments);
        _mockAssignmentRepository.Setup(r => r.GetSubmissionByUserId(It.IsAny<string>(), userId)).ReturnsAsync((AssignmentSubmission?)null);

        var result = await _assignmentService.GetSingleClassAssignments(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", UserType.STUDENT, userId);

        Assert.Single(result);
        Assert.Equal("Title", result[0].Title);
    }

    [Fact]
    public async Task GetSingleClassAssignment_ShouldReturnAssignment()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true)
        {
            Id = assignmentId,
            Author = new User("author", "Author Name", "email", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, [])
        };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);

        var result = await _assignmentService.GetSingleClassAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, UserType.STAFF, "user");

        Assert.NotNull(result);
        Assert.Equal("Title", result.Title);
    }

    [Fact]
    public async Task GetSingleClassAssignment_ShouldThrowIfNotFound()
    {
        string tenantId = "tenant";
        string assignmentId = "assignment";

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class("class", "Class Name", tenantId)]);
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync((Assignment?)null);

        await Assert.ThrowsAsync<AssignmentNotFoundException>(() => _assignmentService.GetSingleClassAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, UserType.STAFF, "user"));
    }

    [Fact]
    public async Task GetSingleClassAssignment_ShouldThrowIfTenantMismatch()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), "otherClass", "author", true) { Id = assignmentId };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);

        await Assert.ThrowsAsync<InvalidTenantException>(() => _assignmentService.GetSingleClassAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, UserType.STAFF, "user"));
    }

    [Fact]
    public async Task CreateAssignment_ShouldCreateAndNotify()
    {
        string tenantId = "tenant";
        string classId = "class";
        string userId = "user";

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockFcmRepository.Setup(r => r.GetStudentsTokensByClassId(classId)).ReturnsAsync(["token"]);

        await _assignmentService.CreateAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", "Title", "Desc", 100, DateTime.UtcNow.AddDays(1), userId, true);

        _mockAssignmentRepository.Verify(r => r.CreateAssignment(It.IsAny<string>(), classId, "Title", "Desc", It.IsAny<DateTime>(), 100, It.IsAny<DateTime>(), userId, true), Times.Once);
        _mockNotificationProvider.Verify(n => n.SendNotifications(It.IsAny<List<string>>(), It.IsAny<string>(), It.IsAny<string>()), Times.Once);
    }

    [Fact]
    public async Task UpdateAssignment_ShouldUpdateIfTenantMatch()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);

        await _assignmentService.UpdateAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, "New Title", "New Desc", DateTime.UtcNow.AddDays(2), 50, false);

        _mockAssignmentRepository.Verify(r => r.UpdateAssignment(assignmentId, "New Title", "New Desc", It.IsAny<DateTime>(), 50, false), Times.Once);
    }

    [Fact]
    public async Task UpdateAssignment_ShouldThrowIfNotFound()
    {
        string tenantId = "tenant";
        string assignmentId = "assignment";

        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync((Assignment?)null);

        await Assert.ThrowsAsync<AssignmentNotFoundException>(() => _assignmentService.UpdateAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, "Title", "Desc", DateTime.UtcNow, 100, true));
    }

    [Fact]
    public async Task UpdateAssignment_ShouldThrowIfTenantMismatch()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), "otherClass", "author", true) { Id = assignmentId };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);

        await Assert.ThrowsAsync<InvalidTenantException>(() => _assignmentService.UpdateAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, "Title", "Desc", DateTime.UtcNow.AddDays(1), 100, true));
    }

    [Fact]
    public async Task DeleteAssignment_ShouldDelete()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);

        await _assignmentService.DeleteAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId);

        _mockAssignmentRepository.Verify(r => r.DeleteAssignment(assignmentId), Times.Once);
    }

    [Fact]
    public async Task DeleteAssignment_ShouldThrowIfNotFound()
    {
        string tenantId = "tenant";
        string assignmentId = "assignment";

        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync((Assignment?)null);

        await Assert.ThrowsAsync<AssignmentNotFoundException>(() => _assignmentService.DeleteAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId));
    }

    [Fact]
    public async Task SubmitAssignment_ShouldGenerateUploadUrl()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        string studentId = "student";
        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);
        _mockAssignmentRepository.Setup(r => r.GetSubmissionByUserId(assignmentId, studentId)).ReturnsAsync((AssignmentSubmission?)null);
        _mockS3Storage.Setup(s => s.GeneratePresignedUploadUrl(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<long>())).Returns("http://url");

        var result = await _assignmentService.SubmitAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, studentId, 100, "application/pdf");

        Assert.Equal("http://url", result.UploadUrl);
        _mockAssignmentRepository.Verify(r => r.CreateSubmission(It.IsAny<string>(), assignmentId, studentId, It.IsAny<string>(), It.IsAny<DateTime>(), AssignmentSubmissionFileStatus.PENDING, null), Times.Once);
    }

    [Fact]
    public async Task SubmitAssignment_ShouldThrowIfInvalidFileType()
    {
        await Assert.ThrowsAsync<InvalidFileException>(() => _assignmentService.SubmitAssignment(new TokenTenantDTO { Id = "tenant", Type = TenantType.SINGLE_CLASS }, "single", "assignment", "student", 100, "invalid/type"));
    }

    [Fact]
    public async Task SubmitAssignment_ShouldThrowIfFileTooLarge()
    {
        await Assert.ThrowsAsync<InvalidFileException>(() => _assignmentService.SubmitAssignment(new TokenTenantDTO { Id = "tenant", Type = TenantType.SINGLE_CLASS }, "single", "assignment", "student", 10 * 1024 * 1024 + 1, "application/pdf"));
    }

    [Fact]
    public async Task SubmitAssignment_ShouldThrowIfAssignmentNotFound()
    {
        _mockAssignmentRepository.Setup(r => r.GetAssignment(It.IsAny<string>())).ReturnsAsync((Assignment?)null);
        await Assert.ThrowsAsync<AssignmentNotFoundException>(() => _assignmentService.SubmitAssignment(new TokenTenantDTO { Id = "tenant", Type = TenantType.SINGLE_CLASS }, "single", "assignment", "student", 100, "application/pdf"));
    }

    [Fact]
    public async Task SubmitAssignment_ShouldThrowIfDueDatePassed()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(-1), classId, "author", true) { Id = assignmentId };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);

        await Assert.ThrowsAsync<AssignmentDueDatePassedException>(() => _assignmentService.SubmitAssignment(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, "student", 100, "application/pdf"));
    }

    [Fact]
    public async Task ConfirmSubmission_ShouldUpdateStatus()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        string studentId = "student";
        string submissionId = "submission";
        string fileHash = "hash";

        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };
        var submission = new AssignmentSubmission(submissionId, fileHash, DateTime.UtcNow, AssignmentSubmissionFileStatus.PENDING, studentId, assignmentId, null);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);
        _mockAssignmentRepository.Setup(r => r.GetSubmissionByUserId(assignmentId, studentId)).ReturnsAsync(submission);
        _mockS3Storage.Setup(s => s.VerifyFileExists(It.IsAny<string>())).ReturnsAsync(true);

        await _assignmentService.ConfirmSubmission(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, studentId);

        _mockAssignmentRepository.Verify(r => r.UpdateSubmissionFileStatus(submissionId, AssignmentSubmissionFileStatus.SUBMITTED), Times.Once);
    }

    [Fact]
    public async Task ConfirmSubmission_ShouldThrowIfSubmissionNotFound()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);
        _mockAssignmentRepository.Setup(r => r.GetSubmissionByUserId(assignmentId, "student")).ReturnsAsync((AssignmentSubmission?)null);

        await Assert.ThrowsAsync<AssignmentSubmissionNotFoundException>(() => _assignmentService.ConfirmSubmission(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, "student"));
    }

    [Fact]
    public async Task ConfirmSubmission_ShouldThrowIfFileMissing()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        string studentId = "student";
        string submissionId = "submission";
        string fileHash = "hash";

        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };
        var submission = new AssignmentSubmission(submissionId, fileHash, DateTime.UtcNow, AssignmentSubmissionFileStatus.PENDING, studentId, assignmentId, null);

        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);
        _mockAssignmentRepository.Setup(r => r.GetSubmissionByUserId(assignmentId, studentId)).ReturnsAsync(submission);
        _mockS3Storage.Setup(s => s.VerifyFileExists(It.IsAny<string>())).ReturnsAsync(false);

        await Assert.ThrowsAsync<AssignmentSubmissionNotFoundException>(() => _assignmentService.ConfirmSubmission(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, studentId));
    }

    [Fact]
    public async Task GetSubmissionFile_ShouldReturnUrl_ForStudent()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        string submissionId = "submission";
        string userId = "student";
        string fileHash = "hash";

        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };
        var submission = new AssignmentSubmission(submissionId, fileHash, DateTime.UtcNow, AssignmentSubmissionFileStatus.SUBMITTED, userId, assignmentId, null);

        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);
        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetSubmissionById(assignmentId, submissionId)).ReturnsAsync(submission);
        _mockS3Storage.Setup(s => s.GeneratePresignedDownloadUrl($"assignments/{fileHash}")).Returns("http://url");

        var result = await _assignmentService.GetSubmissionFile(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, submissionId, userId, UserType.STUDENT);

        Assert.Equal("http://url", result.Url);
    }

    [Fact]
    public async Task GetSubmissionFile_ShouldReturnUrl_ForStaff()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        string submissionId = "submission";
        string userId = "student"; // submission owner
        string staffId = "staff"; // requester
        string fileHash = "hash";

        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };
        var submission = new AssignmentSubmission(submissionId, fileHash, DateTime.UtcNow, AssignmentSubmissionFileStatus.SUBMITTED, userId, assignmentId, null);

        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);
        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetSubmissionById(assignmentId, submissionId)).ReturnsAsync(submission);
        _mockS3Storage.Setup(s => s.GeneratePresignedDownloadUrl($"assignments/{fileHash}")).Returns("http://url");

        var result = await _assignmentService.GetSubmissionFile(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, submissionId, staffId, UserType.STAFF);

        Assert.Equal("http://url", result.Url);
    }

    [Fact]
    public async Task GetSubmissionFile_ShouldThrow_IfAssignmentNotFound()
    {
        _mockAssignmentRepository.Setup(r => r.GetAssignment(It.IsAny<string>())).ReturnsAsync((Assignment?)null);
        await Assert.ThrowsAsync<AssignmentNotFoundException>(() => _assignmentService.GetSubmissionFile(new TokenTenantDTO { Id = "tenant", Type = TenantType.SINGLE_CLASS }, "single", "assignment", "submission", "user", UserType.STUDENT));
    }

    [Fact]
    public async Task GetSubmissionFile_ShouldThrow_IfSubmissionNotFound()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };

        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);
        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetSubmissionById(assignmentId, "submission")).ReturnsAsync((AssignmentSubmission?)null);

        await Assert.ThrowsAsync<AssignmentSubmissionNotFoundException>(() => _assignmentService.GetSubmissionFile(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, "submission", "user", UserType.STUDENT));
    }

    [Fact]
    public async Task GetSubmissionFile_ShouldThrow_IfStudentNotOwner()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        string submissionId = "submission";
        string userId = "student";
        string otherStudentId = "other";

        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };
        var submission = new AssignmentSubmission(submissionId, "hash", DateTime.UtcNow, AssignmentSubmissionFileStatus.SUBMITTED, userId, assignmentId, null);

        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);
        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetSubmissionById(assignmentId, submissionId)).ReturnsAsync(submission);

        await Assert.ThrowsAsync<AssignmentSubmissionNotFoundException>(() => _assignmentService.GetSubmissionFile(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, submissionId, otherStudentId, UserType.STUDENT));
    }

    [Fact]
    public async Task GetSubmissionFile_ShouldThrow_IfFileStatusNotSubmitted()
    {
        string tenantId = "tenant";
        string classId = "class";
        string assignmentId = "assignment";
        string submissionId = "submission";
        string userId = "student";

        var assignment = new Assignment("Title", "Desc", DateTime.UtcNow, 100, DateTime.UtcNow.AddDays(1), classId, "author", true) { Id = assignmentId };
        var submission = new AssignmentSubmission(submissionId, "hash", DateTime.UtcNow, AssignmentSubmissionFileStatus.PENDING, userId, assignmentId, null);

        _mockAssignmentRepository.Setup(r => r.GetAssignment(assignmentId)).ReturnsAsync(assignment);
        _mockClassRepository.Setup(r => r.GetAllClassesByTenantId(tenantId)).ReturnsAsync([new Class(classId, "Class Name", tenantId)]);
        _mockClassRepository.Setup(r => r.GetClassById(classId, tenantId)).ReturnsAsync(new Class(classId, "Class Name", tenantId));
        _mockAssignmentRepository.Setup(r => r.GetSubmissionById(assignmentId, submissionId)).ReturnsAsync(submission);

        await Assert.ThrowsAsync<AssignmentSubmissionNotFoundException>(() => _assignmentService.GetSubmissionFile(new TokenTenantDTO { Id = tenantId, Type = TenantType.SINGLE_CLASS }, "single", assignmentId, submissionId, userId, UserType.STUDENT));
    }
}
