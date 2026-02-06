using Application.DTOs.Announcements;
using Application.DTOs.Assignment;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class AssignmentService(IAssignmentRepository assignmentRepository, IClassRepository classRepository, IFcmTokenRepository fcmRepository, INotificationProvider notificationProvider, IS3Storage s3Storage)
{
    private readonly IAssignmentRepository _assignmentRepository = assignmentRepository;
    private readonly IClassRepository _classRepository = classRepository;
	private readonly IFcmTokenRepository _fcmRepository = fcmRepository;
	private readonly INotificationProvider _notificationProvider = notificationProvider;
	private readonly IS3Storage s3Storage = s3Storage;

	public async Task<List<AssignmentDTO>> GetSingleClassAssignments(string tenantId)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		var assignments = await _assignmentRepository.GetAssignmentsByClassId(classes[0].Id);

		List<AssignmentDTO> list = [];

		foreach (var assignment in assignments)
		{
			list.Add(new AssignmentDTO()
			{
				Id = assignment.Id,
				Title = assignment.Title,
				Description = assignment.Description,
				AuthorName = assignment.Author.Name,
				MaxGrade = assignment.MaxGrade,
				DueDate = assignment.DueDate.ToUniversalTime()
			});
		}

		return list;
	}

	public async Task<string> CreateAssignment(string tenantId, string title, string description, int maxGrade, DateTime dueDate, string userId)
	{
		var uuid = Guid.NewGuid().ToString();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		await _assignmentRepository.CreateAssignment(uuid, classes[0].Id, title, description, DateTime.UtcNow, maxGrade, dueDate, userId);

		var tokens = await _fcmRepository.GetStudentsTokensByClassId(classes[0].Id);

		await _notificationProvider.SendNotifications(tokens, classes[0].Name, $"Assignment: {title}");

		return uuid;
	}

	public async Task UpdateAssignment(string tenantId ,string assignmentId, string title, string description, DateTime dueDate, int maxGrade, string userId)
    {
        var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();
        var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
        if (assignment.ClassId != classes[0].Id) throw new InvalidTenantException();
        await _assignmentRepository.UpdateAssignment(assignmentId, title, description, dueDate, maxGrade, userId);
    }

    public async Task DeleteAssignment(string tenantId, string assignmentId)
    {
        var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();
        var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
        if (assignment.ClassId != classes[0].Id) throw new InvalidTenantException();
        await _assignmentRepository.DeleteAssignment(assignmentId);
    }

	public async Task<AssignmentSubmissionResponseDTO> SubmitAssignment(string tenantId, string assignmentId, string studentId, long size, string type)
	{
		var maxSize = 10 * 1024 * 1024;
		List<string> allowedTypes = ["application/pdf", "application/msword"];

		if(!allowedTypes.Contains(type)) throw new InvalidFileException();
		if (size > maxSize) throw new InvalidFileException();

		var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		
		if (assignment.ClassId != classes[0].Id) throw new InvalidTenantException();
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
	public async Task ConfirmSubmission(string tenantId, string assignmentId, string studentId)
	{

		var assignment = await _assignmentRepository.GetAssignment(assignmentId) ?? throw new AssignmentNotFoundException();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		if (assignment.ClassId != classes[0].Id) throw new InvalidTenantException();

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
}
