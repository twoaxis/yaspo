import { describe, it, expect, beforeEach, afterEach, vi } from 'vitest';
import sinon from 'sinon';
import authenticatedAxios from '../../src/lib/authenticated-client.js';
import AuthService from '../../src/services/auth.service.js';
import { UserExistsError } from '../../src/errors/auth.errors.js';
import * as authUtil from '../../src/util/auth.util.js';
import axios, { AxiosError } from 'axios';

vi.mock('axios', async (importOriginal) => {
    const actual = await importOriginal();
    const mockAxios = vi.fn();
    mockAxios.create = vi.fn(() => ({
        interceptors: {
            request: { use: vi.fn() },
            response: { use: vi.fn() }
        }
    }));
    return {
        ...actual,
        default: mockAxios
    };
});

describe('AuthService', () => {
	let authService;
	let authAxiosStub;

	beforeEach(() => {
		authService = new AuthService();
		vi.spyOn(Storage.prototype, 'getItem').mockImplementation((key) => {
			if (key === 'refresh_token') return 'refresh123';
			if (key === 'access_token') return 'access123';
			return null;
		});
		vi.spyOn(Storage.prototype, 'setItem').mockImplementation(() => {});
		vi.spyOn(Storage.prototype, 'removeItem').mockImplementation(() => {});

		import.meta.env.VITE_API = 'http://api.test';
	});

	afterEach(() => {
		sinon.restore();
		vi.restoreAllMocks();
		vi.clearAllMocks();
	});

	describe('signUp', () => {
		it('should call POST /auth/signup with correct data', async () => {
			const mockResponse = { data: { id: 1, name: 'Alice' } };
			axios.mockResolvedValue(mockResponse);

			const result = await authService.signUp('Alice', 'alice@test.com', 'password123');

			expect(axios).toHaveBeenCalledOnce();
			expect(result).toEqual(mockResponse.data);
		});

		it('should throw UserExistsError if status is 409', async () => {
			const error = new AxiosError('Conflict');
            error.isAxiosError = true;
			error.response = { status: 409 };
			axios.mockRejectedValue(error);

			await expect(authService.signUp('Alice', 'alice@test.com', 'password123')).rejects.toThrow(UserExistsError);
		});
	});

	describe('login', () => {
		it('should call POST /auth/login with correct data', async () => {
			const mockResponse = { data: { access_token: '123' } };
			axios.mockResolvedValue(mockResponse);

			const result = await authService.login('alice@test.com', 'password123');

			expect(axios).toHaveBeenCalledOnce();
			expect(result).toEqual(mockResponse.data);
		});

		it('should throw UserExistsError if status is 401 (based on implementation logic)', async () => {
			const error = new AxiosError('Unauthorized');
            error.isAxiosError = true;
			error.response = { status: 401 };
			axios.mockRejectedValue(error);

			await expect(authService.login('alice@test.com', 'password123')).rejects.toThrow(UserExistsError);
		});
	});

	describe('logout', () => {
		it('should call POST /auth/logout, clear storage, and trigger cb', async () => {
			authenticatedAxios.post = vi.fn().mockResolvedValue();

			const dummyCb = vi.fn();
			vi.spyOn(authUtil, 'logOut').mockReturnValue(dummyCb);

			await authService.logout();

			expect(authenticatedAxios.post).toHaveBeenCalledWith('/auth/logout', { refresh_token: 'refresh123' });
			expect(localStorage.removeItem).toHaveBeenCalledWith('access_token');
			expect(localStorage.removeItem).toHaveBeenCalledWith('refresh_token');
			expect(dummyCb).toHaveBeenCalled();
		});

		it('should clear storage and trigger cb even if API call fails', async () => {
			authenticatedAxios.post = vi.fn().mockRejectedValue(new Error('Logout failed'));

			const dummyCb = vi.fn();
			vi.spyOn(authUtil, 'logOut').mockReturnValue(dummyCb);
			const consoleErrorStub = vi.spyOn(console, 'error').mockImplementation(() => {});

			await authService.logout();

			expect(authenticatedAxios.post).toHaveBeenCalledWith('/auth/logout', { refresh_token: 'refresh123' });
			expect(consoleErrorStub).toHaveBeenCalled();
			expect(localStorage.removeItem).toHaveBeenCalledWith('access_token');
			expect(dummyCb).toHaveBeenCalled();
		});
	});

	describe('forceRefresh', () => {
		it('should POST /auth/refresh and update tokens on success', async () => {
			const mockResponse = { data: { access_token: 'new-acc', refresh_token: 'new-ref' } };
			axios.mockResolvedValue(mockResponse);

			const result = await authService.forceRefresh();

			expect(axios).toHaveBeenCalledOnce();
			expect(localStorage.setItem).toHaveBeenCalledWith('access_token', 'new-acc');
			expect(localStorage.setItem).toHaveBeenCalledWith('refresh_token', 'new-ref');
			expect(result).toBe('new-acc');
		});

		it('should clear storage and trigger logout callback on 401', async () => {
			const error = new AxiosError('Unauthorized');
            error.isAxiosError = true;
			error.response = { status: 401 };
			axios.mockRejectedValue(error);

			const dummyCb = vi.fn();
			vi.spyOn(authUtil, 'logOut').mockReturnValue(dummyCb);

			try {
				await authService.forceRefresh();
			} catch (err) {
			}

			expect(localStorage.removeItem).toHaveBeenCalledWith('access_token');
			expect(localStorage.removeItem).toHaveBeenCalledWith('refresh_token');
			expect(dummyCb).toHaveBeenCalled();
		});
	});
});
