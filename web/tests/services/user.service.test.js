import { describe, it, expect, beforeEach, afterEach } from 'vitest';
import sinon from 'sinon';
import authenticatedAxios from '../../src/lib/authenticated-client.js';
import UserService from '../../src/services/user.service.js';

describe('UserService', () => {
	let userService;
	let axiosStub;

	beforeEach(() => {
		userService = new UserService();
	});

	afterEach(() => {
		sinon.restore();
	});

	describe('updateSelfProfile', () => {
		it('should call POST /users/me with name', async () => {
			const name = 'New Name';
			axiosStub = sinon.stub(authenticatedAxios, 'post').resolves();

			await userService.updateSelfProfile(name);

			expect(axiosStub.calledOnceWithExactly('/users/me', { name })).toBe(true);
		});
	});
});
