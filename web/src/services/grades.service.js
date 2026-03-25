
import authenticatedAxios from "../lib/authenticated-client";

class GradesService {
	async GetGradeSheets(classId = 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/grade-sheets`);
		return response.data;
	}
	async addGrade(data, classId = 'single') {
		await authenticatedAxios.put(`/classes/${classId}/grade-sheets`, data);
	}
	async deleteGrade(sheetId, classId = 'single') {
		await authenticatedAxios.delete(`/classes/${classId}/grade-sheets/${sheetId}`);
	}
	async getGradeRecord(sheetId, classId = 'single') {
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

	async addGradeRecord(sheetId, student_id, grade, classId = 'single') {
		await authenticatedAxios.put(`/classes/${classId}/grade-sheets/${sheetId}/records`, { student_id, grade });
	}
	async deleteGradeRecord(sheetId, recordId, classId = 'single') {
		await authenticatedAxios.delete(`/classes/${classId}/grade-sheets/${sheetId}/records/${recordId}`);
	}
	async updateGradeVisibility(sheetId, visible, classId = 'single') {
		await authenticatedAxios.post(`/classes/${classId}/grade-sheets/${sheetId}/visible`, { visible });

	}

}
export default GradesService;
