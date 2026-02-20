import authenticatedAxios from "../lib/authenticated-client";

class QuizzesService {
	async GetQuizzes() {
		const response = await authenticatedAxios.get(`/quizzes`);
		return response.data;
	}
	async AddQuizzes(data) {
		const response = await authenticatedAxios.put(`/quizzes`, data);
		return response.data;
	}
	async GetQuiz(id) {
		const response = await authenticatedAxios.get(`/quizzes/${id}`);
		return response.data;
	}
	async UpdateQuiz(id, data) {
		const response = await authenticatedAxios.patch(`/quizzes/${id}`, data);
		return response.data;
	}
	async DeleteQuiz(id) {
		const response = await authenticatedAxios.delete(`/quizzes/${id}`);
		return response.data;
	}
	async GetSubmissions(id) {
		const response = await authenticatedAxios.get(`/quizzes/${id}/submissions`);
		return response.data;
	}
	async GetSubmissionDetails(id, submissionId) {
		const response = await authenticatedAxios.get(`/quizzes/${id}/submissions/${submissionId}`);
		return response.data;
	}
	async GetAverageScore(id) {
		const response = await authenticatedAxios.get(`/quizzes/${id}/average-score`);
		return response.data;
	}
}
export default QuizzesService;