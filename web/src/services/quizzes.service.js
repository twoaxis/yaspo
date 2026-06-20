import authenticatedAxios from "../lib/authenticated-client";
import { getDefaultClassId } from "../util/class.util";

class QuizzesService {
	async getQuizzes(classId = getDefaultClassId()) {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes`);
		return response.data;
	}

	async createQuiz(data, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.put(`/classes/${classId}/quizzes`, data);
		return response.data;
	}

	async getQuiz(id, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes/${id}`);
		return response.data;
	}

	async updateQuiz(id, data, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.patch(`/classes/${classId}/quizzes/${id}`, data);
		return response.data;
	}

	async deleteQuiz(id, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.delete(`/classes/${classId}/quizzes/${id}`);
		return response.data;
	}

	async getSubmissions(id, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes/${id}/submissions`);
		return response.data;
	}

	async getSubmissionDetails(id, submissionId, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes/${id}/submissions/${submissionId}`);
		return response.data;
	}

	async getAverageScore(id, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes/${id}/average-score`);
		return response.data;
	}

	async startQuiz(id, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.post(`/classes/${classId}/quizzes/${id}/start`);
		return response.data;
	}

	async submitQuiz(id, answers, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.post(`/classes/${classId}/quizzes/${id}/submit`, {
			answers,
		});
		return response.data;
	}

	async getQuizScore(id, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.get(`/classes/${classId}/quizzes/${id}/score`);
		return response.data;
	}

	async generateQuestions(prompt, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.post(`/classes/${classId}/quizzes/generate-questions`, {
			prompt
		});
		return response.data;
	}

	async gradeSubmissionAnswer(quizId, submissionId, answerId, score, classId = getDefaultClassId()) {
		const response = await authenticatedAxios.put(`/classes/${classId}/quizzes/${quizId}/submissions/${submissionId}/answers/${answerId}/grade`, {
			score
		});
		return response.data;
	}
}

export default QuizzesService;
