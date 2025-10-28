using Domain.Entities;

namespace Domain.Interfaces;

public interface IGradeSheetRepository
{
	Task CreateGradeSheet(string id, string name, string classId, bool isVisible);
	Task DeleteGradeSheet(string id);
	Task<GradeSheet?> GetGradeSheet(string id);
	Task SetGradeSheetVisibility(string id, bool visible);
	Task<List<GradeSheet>> GetGradeSheetsByClassId(string classId);
}
