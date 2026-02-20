import authenticatedAxios from "../lib/authenticated-client";

class QuizzesService {
	async GetQuizzes() {
		const response = await authenticatedAxios.get(`/quizzes`);
		return response.data;
	}
	async AddQuizzes(data) {
		await authenticatedAxios.put(`/quizzes`, data);
	}
}
export default QuizzesService;