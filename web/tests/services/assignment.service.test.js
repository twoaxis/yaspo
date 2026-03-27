import { describe, it, expect, beforeEach, afterEach } from 'vitest';
import sinon from 'sinon';
import axios from 'axios';
import authenticatedAxios from '../../src/lib/authenticated-client.js';
import AssignmentService from '../../src/services/assignment.service.js';
import { UpdateAssignmentNotFoundError } from '../../src/errors/assignment.errors.js';

describe('AssignmentService', () => {
	let assignmentService;
	let axiosStub;
	let regularAxiosStub;

	beforeEach(() => {
		assignmentService = new AssignmentService();
	});

	afterEach(() => {
		sinon.restore();
	});

	describe('getAssignments', () => {
		it('should call GET /classes/:classId/assignments', async () => {
			const mockData = [{ id: 1, title: 'Math Homework' }];
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await assignmentService.getAssignments();

			expect(axiosStub.calledOnceWithExactly('/classes/single/assignments')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('createAssignment', () => {
		it('should call PUT /classes/single/assignments with parameters', async () => {
			const payload = { title: 'New HW', description: 'Desc', max_grade: 100, due_date: '2023-01-01', visible: true };
			axiosStub = sinon.stub(authenticatedAxios, 'put').resolves({ data: { id: 2, ...payload } });

			const result = await assignmentService.createAssignment(payload);

			expect(axiosStub.calledOnceWithExactly('/classes/single/assignments', payload)).toBe(true);
			expect(result.id).toEqual(2);
		});
	});

	describe('updateAssignment', () => {
		it('should call POST /classes/single/assignments/:id with parameters', async () => {
			const payload = { title: 'Updated HW', description: 'Desc', max_grade: 100, due_date: '2023-01-01', visible: true };
			axiosStub = sinon.stub(authenticatedAxios, 'post').resolves({ data: { id: 1, ...payload } });

			const result = await assignmentService.updateAssignment(1, payload);

			expect(axiosStub.calledOnceWithExactly('/classes/single/assignments/1', payload)).toBe(true);
			expect(result.title).toEqual('Updated HW');
		});

		it('should throw UpdateAssignmentNotFoundError if status is 404', async () => {
			const payload = { title: 'Updated HW', description: 'Desc', max_grade: 100, due_date: '2023-01-01', visible: true };

			// We have to mock an AxiosError to pass the `instanceof AxiosError` check.
			const error = new Error('Not Found');
            error.isAxiosError = true;
            error.response = { status: 404 };
			Object.setPrototypeOf(error, axios.AxiosError.prototype);

			axiosStub = sinon.stub(authenticatedAxios, 'post').rejects(error);

			await expect(assignmentService.updateAssignment(1, payload)).rejects.toThrow(UpdateAssignmentNotFoundError);
		});
	});

	describe('deleteAssignment', () => {
		it('should call DELETE /classes/single/assignments/:id', async () => {
			axiosStub = sinon.stub(authenticatedAxios, 'delete').resolves();

			await assignmentService.deleteAssignment(1);

			expect(axiosStub.calledOnceWithExactly('/classes/single/assignments/1')).toBe(true);
		});
	});

	describe('submitAssignment', () => {
		it('should handle the 3-step submission flow', async () => {
			const file = { size: 1024, type: 'application/pdf' };
			const uploadUrl = 'https://s3.url/upload';

			axiosStub = sinon.stub(authenticatedAxios, 'put').resolves({ data: { upload_url: uploadUrl } });
			regularAxiosStub = sinon.stub(axios, 'put').resolves();
			const confirmStub = sinon.stub(authenticatedAxios, 'post').resolves();

			const onProgress = sinon.spy();

			await assignmentService.submitAssignment(1, file, onProgress);

			expect(axiosStub.calledOnceWithExactly('/classes/single/assignments/1/submissions', { size: 1024, type: 'application/pdf' })).toBe(true);
			expect(regularAxiosStub.calledOnce).toBe(true);
			expect(confirmStub.calledOnceWithExactly('/classes/single/assignments/1/submissions/confirm')).toBe(true);
		});
	});

	describe('getAssignmentSubmissions', () => {
		it('should call GET /classes/single/assignments/:id/submissions', async () => {
			const mockData = [{ id: 2, file: 'test.pdf' }];
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await assignmentService.getAssignmentSubmissions(1);

			expect(axiosStub.calledOnceWithExactly('/classes/single/assignments/1/submissions')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('getSubmissionFile', () => {
		it('should call GET /classes/single/assignments/:id/submissions/:subId/file', async () => {
			const mockUrl = 'https://s3.url/file.pdf';
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: { url: mockUrl } });

			const result = await assignmentService.getSubmissionFile(1, 2);

			expect(axiosStub.calledOnceWithExactly('/classes/single/assignments/1/submissions/2/file')).toBe(true);
			expect(result).toEqual(mockUrl);
		});
	});
});
