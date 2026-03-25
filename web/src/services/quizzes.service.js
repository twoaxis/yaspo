import authenticatedAxios from "../lib/authenticated-client";

class QuizzesService {
	async getQuizzes(classId = 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes`);
		return response.data;
	}

	async createQuiz(data, classId = 'single') {
		const response = await authenticatedAxios.put(`/classes/${classId}/quizzes`, data);
		return response.data;
	}

	async getQuiz(id, classId = 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes/${id}`);
		return response.data;
	}

	async updateQuiz(id, data, classId = 'single') {
		const response = await authenticatedAxios.patch(`/classes/${classId}/quizzes/${id}`, data);
		return response.data;
	}

	async deleteQuiz(id, classId = 'single') {
		const response = await authenticatedAxios.delete(`/classes/${classId}/quizzes/${id}`);
		return response.data;
	}

	async getSubmissions(id, classId = 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes/${id}/submissions`);
		return response.data;
	}

	async getSubmissionDetails(id, submissionId, classId = 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes/${id}/submissions/${submissionId}`);
		return response.data;
	}

	async getAverageScore(id, classId = 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes/${id}/average-score`);
		return response.data;
	}

	async startQuiz(id, classId = 'single') {
		const response = await authenticatedAxios.post(`/classes/${classId}/quizzes/${id}/start`);
		return response.data;
	}

	async submitQuiz(id, answers, classId = 'single') {
		const response = await authenticatedAxios.post(`/classes/${classId}/quizzes/${id}/submit`, {
			answers,
		});
		return response.data;
	}

	async getQuizScore(id, classId = 'single') {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes/${id}/score`);
		return response.data;
	}
}

export default QuizzesService;
