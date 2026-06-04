using Application.DTOs.GradeSheets;
using Domain.Enums;
using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;
using Application.DTOs.Tenant;

namespace Application.Services;

public class GradeSheetService(IGradeSheetRepository gradeSheetRepository, IUserRepository userRepository, IClassRepository classRepository, IFcmTokenRepository fcmTokenRepository, INotificationProvider notificationProvider) : BaseClassService(classRepository, userRepository)
{
	private readonly IGradeSheetRepository _gradeSheetRepository = gradeSheetRepository;
	private readonly IFcmTokenRepository _fcmTokenRepository = fcmTokenRepository;
	private readonly INotificationProvider _notificationProvider = notificationProvider;

	public async Task<List<GradeSheetDTO>> GetGradeSheets(TokenTenantDTO tenant, string classId, UserType type, string userId)
	{
		if(type == UserType.STAFF)
		{
			return await GetGradeSheetsForStaff(tenant, classId, userId);
		}
		else
		{
			return await GetGradeSheetsForStudents(tenant, classId, userId);
		}
	}

	private async Task<List<GradeSheetDTO>> GetGradeSheetsForStaff(TokenTenantDTO tenant, string classId, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var sheets = await _gradeSheetRepository.GetGradeSheetsByClassId(resolvedClassId);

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

	private async Task<List<GradeSheetDTO>> GetGradeSheetsForStudents(TokenTenantDTO tenant, string classId, string studentId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, studentId);

		var sheets = await _gradeSheetRepository.GetVisibleGradeSheetsWithRecordForStudent(resolvedClassId, studentId);

		return [.. sheets.Select(sheet => new GradeSheetDTO
		{
			Id = sheet.Id,
			Name = sheet.Name,
			IsVisible = null,
			Grade = sheet.Grades.FirstOrDefault()?.Grade
		})];
	}

	public async Task<StudentGradeDTO> GetStudentGradeForSheet(TokenTenantDTO tenant, string classId, string gradeSheetId, string studentId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, studentId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(gradeSheetId) ?? throw new GradeSheetNotFoundException();
		if (!sheet.IsVisible || sheet.ClassId != resolvedClassId) throw new GradeSheetNotFoundException();

		var record = await _gradeSheetRepository.GetStudentRecordByStudentId(gradeSheetId, studentId)
			?? throw new GradeRecordNotFoundException();

		return new StudentGradeDTO
		{
			GradeSheetId = sheet.Id,
			GradeSheetName = sheet.Name,
			Grade = record.Grade,
		};
	}
	public async Task<List<GradeRecordDTO>> GetGradeSheetRecords(TokenTenantDTO tenant, string classId, string id, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(id) ?? throw new GradeSheetNotFoundException();

		if (sheet.ClassId != resolvedClassId) throw new InvalidTenantException();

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

	public async Task<string> CreateGradeSheet(string name, TokenTenantDTO tenant, string classId, bool isVisible, string userId)
	{
		var uuid = Guid.NewGuid().ToString();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		await _gradeSheetRepository.CreateGradeSheet(uuid, name, resolvedClassId, isVisible);

		return uuid;
	}
	public async Task DeleteGradeSheet(TokenTenantDTO tenant, string classId, string id, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(id) ?? throw new GradeSheetNotFoundException();

		if (sheet.ClassId != resolvedClassId) throw new InvalidTenantException();

		await _gradeSheetRepository.DeleteGradeSheet(id);
	}

	public async Task SetGradeSheetVisibility(TokenTenantDTO tenant, string classId, string id, bool visible, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(id) ?? throw new GradeSheetNotFoundException();

		if (sheet.ClassId != resolvedClassId) throw new InvalidTenantException();

		bool wasHidden = !sheet.IsVisible;
		bool becomingVisible = visible && wasHidden;

		await _gradeSheetRepository.SetGradeSheetVisibility(id, visible);

		if (becomingVisible)
		{
			var studentIds = sheet.Grades.Select(g => g.StudentId).ToList();
			var tokens = await _fcmTokenRepository.GetStudentsTokensWithIdByClassId(resolvedClassId, studentIds);
			await _notificationProvider.SendNotifications(tokens, "Grades are in!", $"Your grade in \"{sheet.Name}\" is now available.");
		}
	}

	public async Task<string> AddStudentGrade(TokenTenantDTO tenant, string classId, string gradeSheetId, string studentId, string grade, string userId)
	{
		var uuid = Guid.NewGuid().ToString();
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(gradeSheetId) ?? throw new GradeSheetNotFoundException();

		if (sheet.ClassId != resolvedClassId) throw new InvalidTenantException();

		var student = await _userRepository.GetUserById(studentId) ?? throw new UserNotFoundException();

		if (student.TenantId != tenant.Id) throw new InvalidTenantException();
		else if (student.Type != UserType.STUDENT) throw new InvalidUserTypeException();

		await _gradeSheetRepository.AddStudentRecord(uuid, gradeSheetId, studentId, grade);

		
		if (sheet.IsVisible)
		{
			var tokens = await _fcmTokenRepository.GetStudentsTokensWithIdByClassId(resolvedClassId, [studentId]);
			await _notificationProvider.SendNotifications(tokens, "New Grade Added", $"A new grade has been added to {sheet.Name}");
		}

		return uuid;
	}

	public async Task<List<string>> AddStudentGrades(TokenTenantDTO tenant, string classId, string gradeSheetId, List<CreateGradeRecordDTO> records, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(gradeSheetId) ?? throw new GradeSheetNotFoundException();

		if (sheet.ClassId != resolvedClassId) throw new InvalidTenantException();

		var studentIdsToNotify = new List<string>();
		var uuids = new List<string>();

		var studentIds = records.Select(r => r.StudentId).Distinct().ToList();
		var students = await _userRepository.GetUsersByIds(studentIds);
		var studentDict = students.ToDictionary(s => s.Id);
		var gradeRecordsToAdd = new List<GradeRecord>();

		foreach (var record in records)
		{
			if (!studentDict.TryGetValue(record.StudentId, out var student)) throw new UserNotFoundException();

			if (student.TenantId != tenant.Id) throw new InvalidTenantException();
			else if (student.Type != UserType.STUDENT) throw new InvalidUserTypeException();

			var uuid = Guid.NewGuid().ToString();
			gradeRecordsToAdd.Add(new GradeRecord(uuid, gradeSheetId, record.StudentId, record.Grade));
			uuids.Add(uuid);
			studentIdsToNotify.Add(record.StudentId);
		}

		if (gradeRecordsToAdd.Count > 0) await _gradeSheetRepository.AddStudentRecords(gradeRecordsToAdd);

		if (sheet.IsVisible && studentIdsToNotify.Count > 0)
		{
			var tokens = await _fcmTokenRepository.GetStudentsTokensWithIdByClassId(resolvedClassId, studentIdsToNotify);
			await _notificationProvider.SendNotifications(tokens, "New Grade Added", $"A new grade has been added to {sheet.Name}");
		}

		return uuids;
	}

	public async Task DeleteStudentRecord(TokenTenantDTO tenant, string classId, string gradeSheetId, string recordId, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(gradeSheetId) ?? throw new GradeSheetNotFoundException();
		if (sheet.ClassId != resolvedClassId) throw new InvalidTenantException();

		var record = await _gradeSheetRepository.GetStudentRecordByRecordId(recordId) ?? throw new GradeRecordNotFoundException();
		if (record.GradeSheetId != gradeSheetId) throw new InvalidGradeSheetException();

		await _gradeSheetRepository.DeleteStudentRecord(recordId);

	}
	public async Task UpdateStudentRecord(TokenTenantDTO tenant, string classId, string gradeSheetId, string recordId, string grade, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var sheet = await _gradeSheetRepository.GetGradeSheet(gradeSheetId) ?? throw new GradeSheetNotFoundException();
		if (sheet.ClassId != resolvedClassId) throw new InvalidTenantException();

		var record = await _gradeSheetRepository.GetStudentRecordByRecordId(recordId) ?? throw new GradeRecordNotFoundException();
		if (record.GradeSheetId != gradeSheetId) throw new InvalidGradeSheetException();

		await _gradeSheetRepository.UpdateStudentRecord(recordId, grade);
		
		if (sheet.IsVisible)
		{
			var tokens = await _fcmTokenRepository.GetStudentsTokensWithIdByClassId(resolvedClassId, [record.StudentId]);
			await _notificationProvider.SendNotifications(tokens, "Grade Updated", $"Your grade in {sheet.Name} has been updated");
		}
	}

}
