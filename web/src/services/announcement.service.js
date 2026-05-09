import authenticatedAxios from "../lib/authenticated-client";
import { getDefaultClassId } from "../util/class.util";

class AnnouncementService {
	async getAnnouncements(classId = getDefaultClassId()) {
		const response = await authenticatedAxios.get(`/classes/${classId}/announcements`);

		return response.data;
	}
	async createAnnouncement(content, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.put(`/classes/${classId}/announcements`, {
			content,
		});
		return response.data; 
	}
	async deleteAnnouncement(id, classId = getDefaultClassId()) {
		await authenticatedAxios.delete(`/classes/${classId}/announcements/${id}`);
	}
}

export default AnnouncementService;
