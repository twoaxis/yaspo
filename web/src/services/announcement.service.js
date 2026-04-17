import authenticatedAxios from "../lib/authenticated-client";

class AnnouncementService {
	async getAnnouncements(classId = localStorage.getItem('selectedClass') || 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/announcements`);

		return response.data;
	}
	async createAnnouncement(content, classId = localStorage.getItem('selectedClass') || 'single') {
		const response = await authenticatedAxios.put(`/classes/${classId}/announcements`, {
			content,
		});
		return response.data; 
	}
	async deleteAnnouncement(id, classId = localStorage.getItem('selectedClass') || 'single') {
		await authenticatedAxios.delete(`/classes/${classId}/announcements/${id}`);
	}
}

export default AnnouncementService;
