import { describe, it, expect, beforeEach, afterEach } from 'vitest';
import sinon from 'sinon';
import axios from 'axios';
import authenticatedAxios from '../../src/lib/authenticated-client.js';
import TenantService from '../../src/services/tenant.service.js';
import { WrongPasswordError } from '../../src/errors/tenant.errors.js';

describe('TenantService', () => {
	let tenantService;
	let axiosStub;

	beforeEach(() => {
		tenantService = new TenantService();
	});

	afterEach(() => {
		sinon.restore();
	});

	describe('createSingleClass', () => {
		it('should call PUT /tenant/single with name, plan, and payment', async () => {
			const plan = 'premium';
			const name = 'My Class';
			const payment = { cardNumber: '1234', holderName: 'Test' };
			axiosStub = sinon.stub(authenticatedAxios, 'put').resolves();

			await tenantService.createSingleClass(plan, name, payment);

			expect(axiosStub.calledOnceWithExactly('/tenant/single', { name, plan, payment })).toBe(true);
		});
	});

	describe('updateClassName', () => {
		it('should call POST /tenant with new name', async () => {
			const newName = 'Updated Class Name';
			const mockData = { id: 1, name: newName };
			axiosStub = sinon.stub(authenticatedAxios, 'post').resolves({ data: mockData });

			const result = await tenantService.updateClassName(newName);

			expect(axiosStub.calledOnceWithExactly('/tenant', { name: newName })).toBe(true);
			expect(result).toEqual(mockData);
		});
	});

	describe('deleteTenant', () => {
		it('should call DELETE /tenant with password data', async () => {
			const password = 'mypassword123';
			const mockData = { success: true };
			axiosStub = sinon.stub(authenticatedAxios, 'delete').resolves({ data: mockData });

			const result = await tenantService.deleteTenant(password);

			expect(axiosStub.calledOnceWithExactly('/tenant', { data: { password } })).toBe(true);
			expect(result).toEqual(mockData);
		});

		it('should throw WrongPasswordError if status is 403', async () => {
			const error = new Error('Forbidden');
            error.isAxiosError = true;
            error.response = { status: 403 };
			Object.setPrototypeOf(error, axios.AxiosError.prototype);
			axiosStub = sinon.stub(authenticatedAxios, 'delete').rejects(error);

			await expect(tenantService.deleteTenant('wrongpass')).rejects.toThrow(WrongPasswordError);
		});
	});
});
