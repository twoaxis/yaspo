import authenticatedAxios from "../lib/authenticated-client";

class QuizzesService {
	async getQuizzes() {
		const response = await authenticatedAxios.get("/quizzes");
		return response.data;
	}

	async createQuiz(data) {
		const response = await authenticatedAxios.put("/quizzes", data);
		return response.data;
	}

	async getQuiz(id) {
		const response = await authenticatedAxios.get(`/quizzes/${id}`);
		return response.data;
	}

	async updateQuiz(id, data) {
		const response = await authenticatedAxios.patch(`/quizzes/${id}`, data);
		return response.data;
	}

	async deleteQuiz(id) {
		const response = await authenticatedAxios.delete(`/quizzes/${id}`);
		return response.data;
	}

	async getSubmissions(id) {
		const response = await authenticatedAxios.get(`/quizzes/${id}/submissions`);
		return response.data;
	}

	async getSubmissionDetails(id, submissionId) {
		const response = await authenticatedAxios.get(`/quizzes/${id}/submissions/${submissionId}`);
		return response.data;
	}

	async getAverageScore(id) {
		const response = await authenticatedAxios.get(`/quizzes/${id}/average-score`);
		return response.data;
	}

	async startQuiz(id) {
		const response = await authenticatedAxios.post(`/quizzes/${id}/start`);
		return response.data;
	}

	async submitQuiz(id, answers) {
		const response = await authenticatedAxios.post(`/quizzes/${id}/submit`, {
			answers,
		});
		return response.data;
	}

	async getQuizScore(id) {
		const response = await authenticatedAxios.get(`/quizzes/${id}/score`);
		return response.data;
	}
}

export default QuizzesService;
