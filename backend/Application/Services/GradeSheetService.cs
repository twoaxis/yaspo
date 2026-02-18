using Application.DTOs.GradeSheets;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class GradeSheetService(IGradeSheetRepository gradeSheetRepository, IUserRepository userRepository, IClassRepository classRepository, IFcmTokenRepository fcmTokenRepository, INotificationProvider notificationProvider)
{
	private readonly IGradeSheetRepository _gradeSheetRepository = gradeSheetRepository;
	private readonly IUserRepository _userRepository = userRepository;
	private readonly IClassRepository _classRepository = classRepository;
	private readonly IFcmTokenRepository _fcmTokenRepository = fcmTokenRepository;
	private readonly INotificationProvider _notificationProvider = notificationProvider;

	public async Task<List<GradeSheetDTO>> GetSingleClassGradeSheets(string tenantId, UserType type, string userId)
	{
		if(type == UserType.STAFF)
		{
			return await GetGradeSheetsForStaff(tenantId);
		}
		else
		{
			return await GetGradeSheetsForStudents(tenantId, userId);
		}
	}

	private async Task<List<GradeSheetDTO>> GetGradeSheetsForStaff(string tenantId)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		var sheets = await _gradeSheetRepository.GetGradeSheetsByClassId(classes[0].Id);

		List<GradeSheetDTO> list = [];

		foreach (var sheet in sheets)
		{
			list.Add(new GradeSheetDTO()
			{
				Id = sheet.Id,
				Name = sheet.Name,
				IsVisible = sheet.IsVisible,
			});
		}

		return list;
	}

	private async Task<List<GradeSheetDTO>> GetGradeSheetsForStudents(string tenantId, string studentId)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		var classId = classes[0].Id;

		var sheets = await _gradeSheetRepository.GetVisibleGradeSheetsWithRecordForStudent(classId, studentId);

		return [.. sheets.Select(sheet => new GradeSheetDTO
		{
			Id = sheet.Id,
			Name = sheet.Name,
			IsVisible = null,
			Grade = sheet.Grades.FirstOrDefault()?.Grade
		})];
	}

	public async Task<StudentGradeDTO> GetStudentGradeForSheet(string tenantId, string gradeSheetId, string studentId)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		var classId = classes[0].Id;

		var sheet = await _gradeSheetRepository.GetGradeSheet(gradeSheetId) ?? throw new GradeSheetNotFoundException();
		if (sheet.ClassId != classId) throw new InvalidTenantException();
		if (!sheet.IsVisible) throw new GradeSheetNotFoundException();

		var record = await _gradeSheetRepository.GetStudentRecordByStudentId(gradeSheetId, studentId)
			?? throw new GradeRecordNotFoundException();

		return new StudentGradeDTO
		{
			GradeSheetId = sheet.Id,
			GradeSheetName = sheet.Name,
			Grade = record.Grade,
		};
	}
	public async Task<List<GradeRecordDTO>> GetGradeSheetRecords(string tenantId, string id)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(id) ?? throw new GradeSheetNotFoundException();

		if (sheet.ClassId != classes[0].Id) throw new InvalidTenantException();

		List<GradeRecordDTO> list = [];

		foreach (var record in sheet.Grades)
		{
			list.Add(new GradeRecordDTO()
			{
				Id = record.Id,
				StudentId = record.StudentId,
				Grade = record.Grade,
			});
		}

		return list;
	}

	public async Task<string> CreateSingleClassGradeSheet(string name, string tenantId, bool isVisible)
	{
		var uuid = Guid.NewGuid().ToString();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		await _gradeSheetRepository.CreateGradeSheet(uuid, name, classes[0].Id, isVisible);

		return uuid;
	}
	public async Task DeleteSingleClassGradeSheet(string id, string tenantId)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(id) ?? throw new GradeSheetNotFoundException();

		if (sheet.ClassId != classes[0].Id) throw new InvalidTenantException();

		await _gradeSheetRepository.DeleteGradeSheet(id);
	}

	public async Task SetSingleClassGradeSheetVisibility(string id, string tenantId, bool visible)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(id) ?? throw new GradeSheetNotFoundException();

		if (sheet.ClassId != classes[0].Id) throw new InvalidTenantException();

		bool wasHidden = !sheet.IsVisible;
		bool becomingVisible = visible && wasHidden;

		await _gradeSheetRepository.SetGradeSheetVisibility(id, visible);

		if (becomingVisible)
		{
			var studentIds = sheet.Grades.Select(g => g.StudentId).ToList();
			var tokens = await _fcmTokenRepository.GetStudentsTokensWithIdByClassId(classes[0].Id, studentIds);
			await _notificationProvider.SendNotifications(tokens, "Grades are in!", $"Your grade in \"{sheet.Name}\" is now available.");
		}
	}

	public async Task<string> AddSingleClassStudentGrade(string tenantId, string gradeSheetId, string studentId, string grade)
	{
		var uuid = Guid.NewGuid().ToString();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(gradeSheetId) ?? throw new GradeSheetNotFoundException();

		if (sheet.ClassId != classes[0].Id) throw new InvalidTenantException();

		var student = await _userRepository.GetUserById(studentId) ?? throw new UserNotFoundException();

		if (student.TenantId != tenantId) throw new InvalidTenantException();
		else if (student.Type != UserType.STUDENT) throw new InvalidUserTypeException();

		await _gradeSheetRepository.AddStudentRecord(uuid, gradeSheetId, studentId, grade);

		
		if (sheet.IsVisible)
		{
			var tokens = await _fcmTokenRepository.GetStudentsTokensWithIdByClassId(classes[0].Id, [studentId]);
			await _notificationProvider.SendNotifications(tokens, "New Grade Added", $"A new grade has been added to {sheet.Name}");
		}

		return uuid;
	}
	public async Task DeleteStudentRecord(string tenantId, string gradeSheetId, string recordId)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(gradeSheetId) ?? throw new GradeSheetNotFoundException();
		if (sheet.ClassId != classes[0].Id) throw new InvalidTenantException();

		var record = await _gradeSheetRepository.GetStudentRecordByRecordId(recordId) ?? throw new GradeRecordNotFoundException();
		if (record.GradeSheetId != gradeSheetId) throw new InvalidGradeSheetException();

		await _gradeSheetRepository.DeleteStudentRecord(recordId);

	}
	public async Task UpdateStudentRecord(string tenantId, string gradeSheetId, string recordId, string grade)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(gradeSheetId) ?? throw new GradeSheetNotFoundException();
		if (sheet.ClassId != classes[0].Id) throw new InvalidTenantException();

		var record = await _gradeSheetRepository.GetStudentRecordByRecordId(recordId) ?? throw new GradeRecordNotFoundException();
		if (record.GradeSheetId != gradeSheetId) throw new InvalidGradeSheetException();

		await _gradeSheetRepository.UpdateStudentRecord(recordId, grade);
		
		if (sheet.IsVisible)
		{
			var tokens = await _fcmTokenRepository.GetStudentsTokensWithIdByClassId(classes[0].Id, [record.StudentId]);
			await _notificationProvider.SendNotifications(tokens, "Grade Updated", $"Your grade in {sheet.Name} has been updated");
		}
	}

}
