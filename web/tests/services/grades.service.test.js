import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest';
import sinon from 'sinon';
import authenticatedAxios from '../../src/lib/authenticated-client.js';
import GradesService from '../../src/services/grades.service.js';

describe('GradesService', () => {
	let gradesService;
	let axiosStub;

	beforeEach(() => {
		gradesService = new GradesService();
	});

	afterEach(() => {
		sinon.restore();
	});

	describe('GetGradeSheets', () => {
		it('should call GET /classes/single/grade-sheets by default', async () => {
			const mockData = [{ id: 1, title: 'Math 101' }];
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await gradesService.GetGradeSheets();

			expect(axiosStub.calledOnceWithExactly('/classes/single/grade-sheets')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('addGrade', () => {
		it('should call PUT /classes/single/grade-sheets with payload', async () => {
			const payload = { title: 'New Grade', max_grade: 100 };
			axiosStub = sinon.stub(authenticatedAxios, 'put').resolves();

			await gradesService.addGrade(payload);

			expect(axiosStub.calledOnceWithExactly('/classes/single/grade-sheets', payload)).toBe(true);
		});
	});

	describe('deleteGrade', () => {
		it('should call DELETE /classes/single/grade-sheets/:sheetId', async () => {
			axiosStub = sinon.stub(authenticatedAxios, 'delete').resolves();

			await gradesService.deleteGrade(1);

			expect(axiosStub.calledOnceWithExactly('/classes/single/grade-sheets/1')).toBe(true);
		});
	});

	describe('getGradeRecord', () => {
		it('should call GET /classes/single/grade-sheets/:sheetId', async () => {
			const mockData = { id: 1, title: 'Test Grade Record' };
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await gradesService.getGradeRecord(1);

			expect(axiosStub.calledOnceWithExactly('/classes/single/grade-sheets/1')).toBe(true);
			expect(result).toEqual(mockData);
		});

		it('should throw Error if status is 404', async () => {
			const error = new Error('Not found');
			error.response = { status: 404 };
			axiosStub = sinon.stub(authenticatedAxios, 'get').rejects(error);

			await expect(gradesService.getGradeRecord(1)).rejects.toThrow();
		});
	});

	describe('addGradeRecord', () => {
		it('should call PUT /classes/single/grade-sheets/:sheetId/records with student_id and grade', async () => {
			const studentId = 123;
			const grade = 95;
			axiosStub = sinon.stub(authenticatedAxios, 'put').resolves();

			await gradesService.addGradeRecord(1, studentId, grade);

			expect(axiosStub.calledOnceWithExactly('/classes/single/grade-sheets/1/records', { student_id: studentId, grade })).toBe(true);
		});
	});

	describe('deleteGradeRecord', () => {
		it('should call DELETE /classes/single/grade-sheets/:sheetId/records/:recordId', async () => {
			axiosStub = sinon.stub(authenticatedAxios, 'delete').resolves();

			await gradesService.deleteGradeRecord(1, 2);

			expect(axiosStub.calledOnceWithExactly('/classes/single/grade-sheets/1/records/2')).toBe(true);
		});
	});

	describe('updateGradeVisibility', () => {
		it('should call POST /classes/single/grade-sheets/:sheetId/visible with visible status', async () => {
			axiosStub = sinon.stub(authenticatedAxios, 'post').resolves();

			await gradesService.updateGradeVisibility(1, true);

			expect(axiosStub.calledOnceWithExactly('/classes/single/grade-sheets/1/visible', { visible: true })).toBe(true);
		});
	});
});
