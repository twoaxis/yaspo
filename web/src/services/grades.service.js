
import authenticatedAxios from "../lib/authenticated-client";

class GradesService {
	async GetGradeSheets(classId = localStorage.getItem('selectedClass') || 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/grade-sheets`);
		return response.data;
	}
	async addGrade(data, classId = localStorage.getItem('selectedClass') || 'single') {
		await authenticatedAxios.put(`/classes/${classId}/grade-sheets`, data);
	}
	async deleteGrade(sheetId, classId = localStorage.getItem('selectedClass') || 'single') {
		await authenticatedAxios.delete(`/classes/${classId}/grade-sheets/${sheetId}`);
	}
	async getGradeRecord(sheetId, classId = localStorage.getItem('selectedClass') || 'single') {
		try {
			const response = await authenticatedAxios.get(`/classes/${classId}/grade-sheets/${sheetId}`);
			return response.data;
		} catch (error) {
			if (error.response && error.response.status === 404) {
				throw new GradeSheetNotFoundError(`Grade sheet with ID ${sheetId} not found.`);
			}
			throw error;
		}
	}

	async addGradeRecord(sheetId, student_id, grade, classId = localStorage.getItem('selectedClass') || 'single') {
		await authenticatedAxios.put(`/classes/${classId}/grade-sheets/${sheetId}/records`, { student_id, grade });
	}

	async bulkAddGradeRecords(sheetId, data, classId = localStorage.getItem('selectedClass') || 'single') {
		await authenticatedAxios.post(`/classes/${classId}/grade-sheets/${sheetId}/records/bulk`, data);
	}
	async deleteGradeRecord(sheetId, recordId, classId = localStorage.getItem('selectedClass') || 'single') {
		await authenticatedAxios.delete(`/classes/${classId}/grade-sheets/${sheetId}/records/${recordId}`);
	}
	async updateGradeVisibility(sheetId, visible, classId = localStorage.getItem('selectedClass') || 'single') {
		await authenticatedAxios.post(`/classes/${classId}/grade-sheets/${sheetId}/visible`, { visible });

	}

}
export default GradesService;
