import { describe, it, expect, beforeEach, afterEach } from 'vitest';
import sinon from 'sinon';
import authenticatedAxios from '../../src/lib/authenticated-client.js';
import StaffService from '../../src/services/staff.service.js';
import { EmailAlreadyExistsError } from '../../src/errors/student.errors.js';

describe('StaffService', () => {
	let staffService;
	let axiosStub;

	beforeEach(() => {
		staffService = new StaffService();
	});

	afterEach(() => {
		sinon.restore();
	});

	describe('getStaff', () => {
		it('should call GET /staff and return data', async () => {
			const mockData = [{ id: 1, name: 'Alice' }];
			axiosStub = sinon.stub(authenticatedAxios, 'get').resolves({ data: mockData });

			const result = await staffService.getStaff();

			expect(axiosStub.calledOnceWithExactly('/staff')).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('addStaff', () => {
		it('should call PUT /staff with payload', async () => {
			const payload = { name: 'Bob', email: 'bob@example.com' };
			axiosStub = sinon.stub(authenticatedAxios, 'put').resolves();

			await staffService.addStaff(payload);

			expect(axiosStub.calledOnceWithExactly('/staff', payload)).toBe(true);
		});

		it('should throw EmailAlreadyExistsError if status is 409', async () => {
			const payload = { email: 'test@example.com' };
			const error = new Error('Conflict');
			error.response = { status: 409 };
			axiosStub = sinon.stub(authenticatedAxios, 'put').rejects(error);

			await expect(staffService.addStaff(payload)).rejects.toThrow(EmailAlreadyExistsError);
		});

		it('should throw original error if status is not 409', async () => {
			const payload = { email: 'test@example.com' };
			const error = new Error('Server Error');
			error.response = { status: 500 };
			axiosStub = sinon.stub(authenticatedAxios, 'put').rejects(error);

			await expect(staffService.addStaff(payload)).rejects.toThrow('Server Error');
		});
	});

	describe('deleteStaff', () => {
		it('should call DELETE /staff/:id', async () => {
			axiosStub = sinon.stub(authenticatedAxios, 'delete').resolves();

			await staffService.deleteStaff(123);

			expect(axiosStub.calledOnceWithExactly('/staff/123')).toBe(true);
		});
	});

	describe('updateStaff', () => {
		it('should call PATCH /staff/:id with body', async () => {
			const payload = { name: 'Bobby' };
			axiosStub = sinon.stub(authenticatedAxios, 'patch').resolves();

			await staffService.updateStaff(123, payload);

			expect(axiosStub.calledOnceWithExactly('/staff/123', payload)).toBe(true);
		});
	});

	describe('resetStaffPassword', () => {
		it('should call POST /staff/:id/password with body', async () => {
			const payload = { password: 'newpass' };
			axiosStub = sinon.stub(authenticatedAxios, 'post').resolves();

			await staffService.resetStaffPassword(123, payload);

			expect(axiosStub.calledOnceWithExactly('/staff/123/password', payload)).toBe(true);
		});
	});
});
