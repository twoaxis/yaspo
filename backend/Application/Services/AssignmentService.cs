using Application.DTOs.Announcements;
using Application.DTOs.Assignment;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Application.DTOs.Tenant;

namespace Application.Services;

public class AssignmentService(IAssignmentRepository assignmentRepository, IClassRepository classRepository, IFcmTokenRepository fcmRepository, IUserRepository userRepository, INotificationProvider notificationProvider, IS3Storage s3Storage) : BaseClassService(classRepository, userRepository)
{
    private readonly IAssignmentRepository _assignmentRepository = assignmentRepository;

	private readonly IFcmTokenRepository _fcmRepository = fcmRepository;
	private readonly INotificationProvider _notificationProvider = notificationProvider;
	private readonly IS3Storage s3Storage = s3Storage;

	public async Task<List<AssignmentDTO>> GetAssignments(TokenTenantDTO tenant, string classId, UserType type, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);
		var assignments = await _assignmentRepository.GetAssignmentsByClassId(resolvedClassId);

		assignments = type == UserType.STUDENT
			? [.. assignments.Where(assignment => assignment.IsVisible)]
			: assignments;

		List<AssignmentDTO> list = [];

		Dictionary<string, AssignmentSubmission> submissionsDict = [];
		if (type == UserType.STUDENT && assignments.Count > 0)
		{
			var assignmentIds = assignments.Select(a => a.Id).ToList();
			var submissions = await _assignmentRepository.GetSubmissionsForAssignmentsByUser(assignmentIds, userId);
			submissionsDict = submissions.ToDictionary(s => s.AssignmentId);
		}

		foreach (var assignment in assignments)
		{
			AssignmentSubmission? submission = null;
			if (type == UserType.STUDENT)
			{
				submissionsDict.TryGetValue(assignment.Id, out submission);
			}

			list.Add(new AssignmentDTO()
			{
				Id = assignment.Id,
				Title = assignment.Title,
				Description = assignment.Description,
				AuthorName = assignment.Author.Name,
				MaxGrade = assignment.MaxGrade,
				DueDate = assignment.DueDate.ToUniversalTime(),
				IsVisible = type == UserType.STAFF ? assignment.IsVisible : null,
				Submitted = type == UserType.STUDENT
					? submission != null
					: null,
				Grade = type == UserType.STUDENT
					? submission?.Grade
					: null
			});
		}

		return list;
	}
	public async Task<AssignmentDTO> GetAssignment(TokenTenantDTO tenant, string classId, string assignmentId, UserType type, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);
		var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();

		if (assignment.ClassId != resolvedClassId)
			throw new InvalidTenantException();

		if(type == UserType.STUDENT && !assignment.IsVisible)
			throw new AssignmentNotFoundException();

		var submission = type == UserType.STUDENT
			? await _assignmentRepository.GetSubmissionByUserId(assignment.Id, userId)
			: null;

		return new AssignmentDTO()
		{
			Id = assignment.Id,
			Title = assignment.Title,
			Description = assignment.Description,
			AuthorName = assignment.Author.Name,
			MaxGrade = assignment.MaxGrade,
			DueDate = assignment.DueDate.ToUniversalTime(),
			IsVisible = type == UserType.STAFF ? assignment.IsVisible : null,
			Submitted = type == UserType.STUDENT ? submission != null : null,
			Grade = type == UserType.STUDENT ? submission?.Grade : null
		};
	}

	public async Task<string> CreateAssignment(TokenTenantDTO tenant, string classId, string title, string description, int maxGrade, DateTime dueDate, string userId, bool visible)
	{
		if (dueDate.ToUniversalTime() <= DateTime.UtcNow) throw new InvalidAssignmentException();

		var uuid = Guid.NewGuid().ToString();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		await _assignmentRepository.CreateAssignment(uuid, resolvedClassId, title, description, DateTime.UtcNow, maxGrade, dueDate, userId, visible);

		var tokens = await _fcmRepository.GetStudentsTokensByClassId(resolvedClassId);

        var _class = await _classRepository.GetClassById(resolvedClassId, tenant.Id);
		await _notificationProvider.SendNotifications(tokens, _class!.Name, $"Assignment: {title}");

		return uuid;
	}

	public async Task UpdateAssignment(TokenTenantDTO tenant, string classId, string assignmentId, string title, string description, DateTime dueDate, int maxGrade, bool visible, string userId)
    {
        var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();

		if (dueDate.ToUniversalTime() <= DateTime.UtcNow && Math.Abs((dueDate.ToUniversalTime() - assignment.DueDate.ToUniversalTime()).TotalSeconds) > 1) throw new InvalidAssignmentException();

		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);
        if (assignment.ClassId != resolvedClassId) throw new InvalidTenantException();
        await _assignmentRepository.UpdateAssignment(assignmentId, title, description, dueDate, maxGrade, visible);
    }

    public async Task DeleteAssignment(TokenTenantDTO tenant, string classId, string assignmentId, string userId)
    {
        var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();
        var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);
        if (assignment.ClassId != resolvedClassId) throw new InvalidTenantException();
        await _assignmentRepository.DeleteAssignment(assignmentId);
    }

	public async Task<AssignmentSubmissionResponseDTO> SubmitAssignment(TokenTenantDTO tenant, string classId, string assignmentId, string studentId, long size, string type)
	{
		var maxSize = 10 * 1024 * 1024;
		List<string> allowedTypes = ["application/pdf", "application/zip"];

		if(!allowedTypes.Contains(type)) throw new InvalidFileException();
		if (size > maxSize) throw new InvalidFileException();

		var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, studentId);
		
		if(!assignment.IsVisible) throw new AssignmentNotFoundException();
		if (assignment.ClassId != resolvedClassId) throw new InvalidTenantException();
		if (DateTime.UtcNow > assignment.DueDate) throw new AssignmentDueDatePassedException();

		var assignmentSubmission = await _assignmentRepository.GetSubmissionByUserId(assignmentId, studentId);
		
		if(assignmentSubmission == null)
		{
			var uuid = Guid.NewGuid().ToString();
			var fileHash = Guid.NewGuid().ToString();
			await _assignmentRepository.CreateSubmission(uuid, assignmentId, studentId, fileHash, DateTime.UtcNow, AssignmentSubmissionFileStatus.PENDING, null);

			return new AssignmentSubmissionResponseDTO
			{
				UploadUrl = s3Storage.GeneratePresignedUploadUrl($"assignments/{fileHash}", type, size)
			};
		}
		else
		{
			await _assignmentRepository.UpdateSubmissionFileStatus(assignmentSubmission.Id, AssignmentSubmissionFileStatus.PENDING);
			return new AssignmentSubmissionResponseDTO
			{
				UploadUrl = s3Storage.GeneratePresignedUploadUrl($"assignments/{assignmentSubmission.FileHash}", type, size)
			};
		}

	}
	public async Task<AssignmentSubmissionFileDTO> GetSubmissionFile(TokenTenantDTO tenant, string classId, string assignmentId, string submissionId, string userId, UserType type)
	{
		var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		if (assignment.ClassId != resolvedClassId) throw new InvalidTenantException();

		var submission = await _assignmentRepository.GetSubmissionById(assignmentId, submissionId) ?? throw new AssignmentSubmissionNotFoundException();

		if (type == UserType.STUDENT)
		{
			if (submission.UserId != userId)
			{
				throw new AssignmentSubmissionNotFoundException();
			}
		}

		if (submission.FileStatus != AssignmentSubmissionFileStatus.SUBMITTED)
		{
			throw new AssignmentSubmissionNotFoundException();
		}

		return new AssignmentSubmissionFileDTO
		{
			Url = s3Storage.GeneratePresignedDownloadUrl($"assignments/{submission.FileHash}")
		};
	}

	public async Task ConfirmSubmission(TokenTenantDTO tenant, string classId, string assignmentId, string studentId)
	{

		var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, studentId);

		if(!assignment.IsVisible) throw new AssignmentNotFoundException();
		if (assignment.ClassId != resolvedClassId) throw new InvalidTenantException();

		var assignmentSubmission = await _assignmentRepository.GetSubmissionByUserId(assignmentId, studentId) ?? throw new AssignmentSubmissionNotFoundException();
		if(assignmentSubmission.FileStatus != AssignmentSubmissionFileStatus.PENDING) throw new AssignmentSubmissionAlreadyExists();
		if(assignmentSubmission.AssignmentId != assignmentId) throw new AssignmentSubmissionNotFoundException();

		if(await s3Storage.VerifyFileExists($"assignments/{assignmentSubmission.FileHash}"))
		{
			await _assignmentRepository.UpdateSubmissionFileStatus(assignmentSubmission.Id, AssignmentSubmissionFileStatus.SUBMITTED);
		}
		else
		{
			throw new AssignmentSubmissionNotFoundException();
		}
	}

	public async Task GradeSubmission(TokenTenantDTO tenant, string classId, string assignmentId, string submissionId, int grade, string userId)
	{
		var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		if (assignment.ClassId != resolvedClassId) throw new InvalidTenantException();

		if (grade < 0 || grade > assignment.MaxGrade) throw new InvalidGradeException();

		var submission = await _assignmentRepository.GetSubmissionById(assignmentId, submissionId) ?? throw new AssignmentSubmissionNotFoundException();

		if (submission.FileStatus != AssignmentSubmissionFileStatus.SUBMITTED)
		{
			throw new AssignmentSubmissionNotFoundException();
		}

		await _assignmentRepository.GradeSubmission(submissionId, grade);
	}

	public async Task<List<AssignmentSubmissionDTO>> GetAssignmentSubmissions(TokenTenantDTO tenant, string classId, string assignmentId, string userId)
	{
		var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);
		if (assignment.ClassId != resolvedClassId) throw new InvalidTenantException();

		var submissions = await _assignmentRepository.GetSubmissionsByAssignmentId(assignmentId);

		return [.. submissions
			.Where(s => s.FileStatus == AssignmentSubmissionFileStatus.SUBMITTED)
			.Select(s => new AssignmentSubmissionDTO
			{
				Id = s.Id,
				StudentId = s.UserId,
				StudentName = s.User.Name,
				SubmittedAt = s.SubmittedAt,
				Grade = s.Grade
			})];
	}
}
