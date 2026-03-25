import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest';
import sinon from 'sinon';
import authenticatedAxios from '../../src/lib/authenticated-client.js';
import StudentService from '../../src/services/student.service.js';
import { EmailAlreadyExistsError } from '../../src/errors/student.errors.js';

describe('StudentService', () => {
	let studentService;
	let axiosStub;

	beforeEach(() => {
		studentService = new StudentService();
	});

	afterEach(() => {
		sinon.restore();
	});

	describe('getStudents', () => {
		it('should call GET /students and return response data', async () => {
			const mockData = [{ id: 1, name: 'John Doe' }];
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await studentService.getStudents();

			expect(axiosStub.calledOnceWithExactly('/students')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('addStudent', () => {
		it('should call PUT /students with payload', async () => {
			const payload = { email: 'test@example.com', name: 'John' };
			axiosStub = sinon.stub(authenticatedAxios, 'put').resolves();

			await studentService.addStudent(payload);

			expect(axiosStub.calledOnceWithExactly('/students', payload)).toBe(true);
		});

		it('should throw EmailAlreadyExistsError if status is 409', async () => {
			const payload = { email: 'test@example.com' };
			const err = new Error('Conflict');
			err.response = { status: 409 };
			axiosStub = sinon.stub(authenticatedAxios, 'put').rejects(err);

			await expect(studentService.addStudent(payload)).rejects.toThrow(EmailAlreadyExistsError);
		});

		it('should throw original error if status is not 409', async () => {
			const payload = { email: 'test@example.com' };
			const err = new Error('Server Error');
			err.response = { status: 500 };
			axiosStub = sinon.stub(authenticatedAxios, 'put').rejects(err);

			await expect(studentService.addStudent(payload)).rejects.toThrow('Server Error');
		});
	});

	describe('deleteStudent', () => {
		it('should call DELETE /students/:id', async () => {
			axiosStub = sinon.stub(authenticatedAxios, 'delete').resolves();

			await studentService.deleteStudent(123);

			expect(axiosStub.calledOnceWithExactly('/students/123')).toBe(true);
		});
	});

	describe('updateStudent', () => {
		it('should call PATCH /students/:id with payload', async () => {
			const payload = { name: 'Jane' };
			axiosStub = sinon.stub(authenticatedAxios, 'patch').resolves();

			await studentService.updateStudent(123, payload);

			expect(axiosStub.calledOnceWithExactly('/students/123', payload)).toBe(true);
		});

		it('should throw EmailAlreadyExistsError if status is 409', async () => {
			const payload = { email: 'test@example.com' };
			const err = new Error('Conflict');
			err.response = { status: 409 };
			axiosStub = sinon.stub(authenticatedAxios, 'patch').rejects(err);

			await expect(studentService.updateStudent(123, payload)).rejects.toThrow(EmailAlreadyExistsError);
		});
	});

	describe('resetPassword', () => {
		it('should call POST /students/:id/password with payload', async () => {
			const payload = { password: 'newpassword123' };
			axiosStub = sinon.stub(authenticatedAxios, 'post').resolves();

			await studentService.resetPassword(123, payload);

			expect(axiosStub.calledOnceWithExactly('/students/123/password', payload)).toBe(true);
		});
	});
});
