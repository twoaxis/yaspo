import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest';
import sinon from 'sinon';
import authenticatedAxios from '../../src/lib/authenticated-client.js';
import QuizzesService from '../../src/services/quizzes.service.js';

describe('QuizzesService', () => {
	let quizzesService;
	let axiosStub;

	beforeEach(() => {
		quizzesService = new QuizzesService();
	});

	afterEach(() => {
		sinon.restore();
	});

	describe('getQuizzes', () => {
		it('should call GET /classes/single/quizzes', async () => {
			const mockData = [{ id: 1, title: 'Quiz 1' }];
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await quizzesService.getQuizzes();

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('createQuiz', () => {
		it('should call PUT /classes/single/quizzes', async () => {
			const payload = { title: 'New Quiz' };
			const mockData = { id: 2, ...payload };
			axiosStub = sinon.stub(authenticatedAxios, 'put').resolves({ data: mockData });

			const result = await quizzesService.createQuiz(payload);

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes', payload)).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('getQuiz', () => {
		it('should call GET /classes/single/quizzes/:id', async () => {
			const mockData = { id: 1, title: 'Quiz 1' };
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await quizzesService.getQuiz(1);

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes/1')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('updateQuiz', () => {
		it('should call PATCH /classes/single/quizzes/:id', async () => {
			const payload = { title: 'Updated Quiz' };
			const mockData = { id: 1, ...payload };
			axiosStub = sinon.stub(authenticatedAxios, 'patch').resolves({ data: mockData });

			const result = await quizzesService.updateQuiz(1, payload);

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes/1', payload)).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('deleteQuiz', () => {
		it('should call DELETE /classes/single/quizzes/:id', async () => {
			const mockData = { success: true };
			axiosStub = sinon.stub(authenticatedAxios, 'delete').resolves({ data: mockData });

			const result = await quizzesService.deleteQuiz(1);

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes/1')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('getSubmissions', () => {
		it('should call GET /classes/single/quizzes/:id/submissions', async () => {
			const mockData = [{ id: 1, score: 90 }];
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await quizzesService.getSubmissions(1);

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes/1/submissions')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('getSubmissionDetails', () => {
		it('should call GET /classes/single/quizzes/:id/submissions/:submissionId', async () => {
			const mockData = { id: 2, score: 95 };
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await quizzesService.getSubmissionDetails(1, 2);

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes/1/submissions/2')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('getAverageScore', () => {
		it('should call GET /classes/single/quizzes/:id/average-score', async () => {
			const mockData = { average: 85 };
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await quizzesService.getAverageScore(1);

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes/1/average-score')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('startQuiz', () => {
		it('should call POST /classes/single/quizzes/:id/start', async () => {
			const mockData = { started: true };
			axiosStub = sinon.stub(authenticatedAxios, 'post').resolves({ data: mockData });

			const result = await quizzesService.startQuiz(1);

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes/1/start')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('submitQuiz', () => {
		it('should call POST /classes/single/quizzes/:id/submit with answers', async () => {
			const answers = [1, 2, 3];
			const mockData = { score: 100 };
			axiosStub = sinon.stub(authenticatedAxios, 'post').resolves({ data: mockData });

			const result = await quizzesService.submitQuiz(1, answers);

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes/1/submit', { answers })).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('getQuizScore', () => {
		it('should call GET /classes/single/quizzes/:id/score', async () => {
			const mockData = { score: 90 };
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await quizzesService.getQuizScore(1);

			expect(axiosStub.calledOnceWithExactly('/classes/single/quizzes/1/score')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});
});
