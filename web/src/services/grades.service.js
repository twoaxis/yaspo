
import authenticatedAxios from "../lib/authenticated-client";

class GradesService {
	async GetGradeSheets() {
		const response = await authenticatedAxios.get(`/grade-sheets`);
		return response.data;
	}
	async addGrade(data) {
		await authenticatedAxios.put("/grade-sheets", data);
	}
	async deleteGrade(sheetId) {
		await authenticatedAxios.delete(`/grade-sheets/${sheetId}`);
	}
	async getGradeRecord(sheetId) {
		try {
			const response = await authenticatedAxios.get(`/grade-sheets/${sheetId}`);
			return response.data;
		} catch (error) {
			if (error.response && error.response.status === 404) {
				throw new GradeSheetNotFoundError(`Grade sheet with ID ${sheetId} not found.`);
			}
			throw error;
		}
	}

	async addGradeRecord(sheetId, student_id, grade) {
		await authenticatedAxios.put(`/grade-sheets/${sheetId}/records`, { student_id, grade });
	}
	async deleteGradeRecord(sheetId, recordId) {
		await authenticatedAxios.delete(`/grade-sheets/${sheetId}/records/${recordId}`);
	}
	async updateGradeVisibility(sheetId, visible) {
		await authenticatedAxios.post(`/grade-sheets/${sheetId}/visible`, { visible });

	}

}
export default GradesService;
