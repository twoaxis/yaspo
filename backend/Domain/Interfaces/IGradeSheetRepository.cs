using Domain.Entities;

namespace Domain.Interfaces;

public interface IGradeSheetRepository
{
	Task CreateGradeSheet(string id, string name, string classId, bool isVisible);
	Task DeleteGradeSheet(string id);
	Task<GradeSheet?> GetGradeSheet(string id);
	Task SetGradeSheetVisibility(string id, bool visible);
	Task<List<GradeSheet>> GetGradeSheetsByClassId(string classId);
	Task<GradeRecord?> GetStudentRecordByStudentId(string gradeSheetId, string studentId);
	Task<GradeRecord?> GetStudentRecordByRecordId(string id);
	Task DeleteStudentRecord(string id);
	Task UpdateStudentRecord(string id, string grade);
	Task AddStudentRecord(string id, string gradeSheetId, string studentId, string grade);
	Task AddStudentRecords(IEnumerable<GradeRecord> records);
	Task<List<GradeSheet>> GetVisibleGradeSheetsWithRecordForStudent(string classId, string studentId);
}
