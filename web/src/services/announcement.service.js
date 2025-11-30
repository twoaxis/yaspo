import authenticatedAxios from "../lib/authenticated-client";

class AnnouncementService {

	async getAnnouncements() {
		const response = await authenticatedAxios.get("/announcements");
		
		return response.data;
	}
	async createAnnouncement(content) {
		await authenticatedAxios.put("/announcements", {
			content
		});
	}
	async deleteAnnouncement(id) {
		await authenticatedAxios.delete(`/announcements/${id}`);
	}
}

export default AnnouncementService;