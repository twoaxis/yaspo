import authenticatedAxios from "../lib/authenticated-client";

class QuizService {
	async getAllQuizzes() {
		const response = await authenticatedAxios.get("/quizzes");
		return response.data;
	}

	async getQuizById(id) {
		const response = await authenticatedAxios.get(`/quizzes/${id}`);
		return response.data;
	}

	async startQuiz(id) {
		const response = await authenticatedAxios.post(`/quizzes/${id}/start`);
		return response.data;
	}

	async submitQuiz(id, answers) {
		const response = await authenticatedAxios.post(`/quizzes/${id}/submit`, { answers });
		return response.data;
	}

	async getQuizScore(id) {
		const response = await authenticatedAxios.get(`/quizzes/${id}/score`);
		return response.data;
	}
}

export default QuizService;
