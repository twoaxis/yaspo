import authenticatedAxios from "../lib/authenticated-client";

import { getDefaultClassId } from "../util/class.util";

class GradesService {
	async GetGradeSheets(classId = getDefaultClassId()) {
		const response = await authenticatedAxios.get(`/classes/${classId}/grade-sheets`);
		return response.data;
	}
	async addGrade(data, classId = getDefaultClassId()) {
		await authenticatedAxios.put(`/classes/${classId}/grade-sheets`, data);
	}
	async deleteGrade(sheetId, classId = getDefaultClassId()) {
		await authenticatedAxios.delete(`/classes/${classId}/grade-sheets/${sheetId}`);
	}
	async getGradeRecord(sheetId, classId = getDefaultClassId()) {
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

	async addGradeRecord(sheetId, student_id, grade, classId = getDefaultClassId()) {
		await authenticatedAxios.put(`/classes/${classId}/grade-sheets/${sheetId}/records`, { student_id, grade });
	}

	async bulkAddGradeRecords(sheetId, data, classId = getDefaultClassId()) {
		await authenticatedAxios.post(`/classes/${classId}/grade-sheets/${sheetId}/records/bulk`, data);
	}
	async deleteGradeRecord(sheetId, recordId, classId = getDefaultClassId()) {
		await authenticatedAxios.delete(`/classes/${classId}/grade-sheets/${sheetId}/records/${recordId}`);
	}
	async updateGradeVisibility(sheetId, visible, classId = getDefaultClassId()) {
		await authenticatedAxios.post(`/classes/${classId}/grade-sheets/${sheetId}/visible`, { visible });

	}

}
export default GradesService;
