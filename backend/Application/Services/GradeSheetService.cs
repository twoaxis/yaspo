using Application.DTOs.Student;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class GradeSheetService(IGradeSheetRepository gradeSheetRepository, IClassRepository classRepository)
{
	private readonly IGradeSheetRepository _gradeSheetRepository = gradeSheetRepository;
	private readonly IClassRepository _classRepository = classRepository;

	public async Task<List<GradeSheetDTO>> GetSingleClassGradeSheets(string tenantId)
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

		await _gradeSheetRepository.SetGradeSheetVisibility(id, visible);
	}
}
