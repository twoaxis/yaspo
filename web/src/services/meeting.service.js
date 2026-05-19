import authenticatedAxios from "../lib/authenticated-client";
import { getDefaultClassId } from "../util/class.util";

class MeetingService {
	async getMeetings(classId = getDefaultClassId()) {
		const response = await authenticatedAxios.get(`/classes/${classId}/meetings`);
		return response.data;
	}

	async startMeeting(name, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.post(`/classes/${classId}/meetings`, { name });
		return response.data; // { meeting, token }
	}

	async joinMeeting(meetingId, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.post(`/classes/${classId}/meetings/${meetingId}/join`);
		return response.data; // { token }
	}

	async endMeeting(meetingId, classId = getDefaultClassId()) {
		await authenticatedAxios.post(`/classes/${classId}/meetings/${meetingId}/end`);
	}

	async leaveMeeting(meetingId, classId = getDefaultClassId()) {
		await authenticatedAxios.post(`/classes/${classId}/meetings/${meetingId}/leave`);
	}

	async getChatMessages(meetingId, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.get(`/classes/${classId}/meetings/${meetingId}/chat`);
		return response.data;
	}

	async sendChatMessage(meetingId, message, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.post(`/classes/${classId}/meetings/${meetingId}/chat`, { message });
		return response.data;
	}
}

export default MeetingService;
