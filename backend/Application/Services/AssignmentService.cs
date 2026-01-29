using Application.DTOs.Announcements;
using Application.DTOs.Assignment;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class AssignmentService(IAssignmentRepository assignmentRepository, IClassRepository classRepository, IFcmTokenRepository fcmRepository, INotificationProvider notificationProvider)
{
    private readonly IAssignmentRepository _assignmentRepository = assignmentRepository;
    private readonly IClassRepository _classRepository = classRepository;
	private readonly IFcmTokenRepository _fcmRepository = fcmRepository;
	private readonly INotificationProvider _notificationProvider = notificationProvider;

	public async Task<List<AssignmentDTO>> GetSingleClassAssignments(string tenantId)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		var announcements = await _assignmentRepository.GetAssignmentsByClassId(classes[0].Id);

		List<AssignmentDTO> list = [];

		foreach (var announcement in announcements)
		{
			list.Add(new AssignmentDTO()
			{
				Id = announcement.Id,
				Title = announcement.Title,
				Description = announcement.Description,
				AuthorName = announcement.Author.Name,
				DueDate = announcement.DueDate.ToUniversalTime()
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

		await _notificationProvider.SendNotifications(tokens, "New Assignment", title);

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
}
