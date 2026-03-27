import React from 'react';
import { renderHook } from '@testing-library/react';
import { describe, it, expect } from 'vitest';
import usePermission from '../../src/hooks/usePermission.js';
import UserContext from '../../src/context/UserContext.js';

describe('usePermission hook', () => {

	const wrapperWithUser = (user) => ({ children }) => (
		<UserContext.Provider value={{ user }}>
			{children}
		</UserContext.Provider>
	);

	describe('hasPermission', () => {
		it('returns false if user is null', () => {
			const { result } = renderHook(() => usePermission(), { wrapper: wrapperWithUser(null) });
			expect(result.current.hasPermission('admin')).toBe(false);
		});

		it('returns false if user has no permissions array', () => {
			const { result } = renderHook(() => usePermission(), { wrapper: wrapperWithUser({ name: 'John' }) });
			expect(result.current.hasPermission('admin')).toBe(false);
		});

		it('returns true if user has the requested permission', () => {
			const { result } = renderHook(() => usePermission(), {
				wrapper: wrapperWithUser({ permissions: ['admin', 'edit'] })
			});
			expect(result.current.hasPermission('admin')).toBe(true);
		});

		it('returns false if user does not have the requested permission', () => {
			const { result } = renderHook(() => usePermission(), {
				wrapper: wrapperWithUser({ permissions: ['view'] })
			});
			expect(result.current.hasPermission('admin')).toBe(false);
		});
	});

	describe('hasAnyPermission', () => {
		it('returns false if user is null', () => {
			const { result } = renderHook(() => usePermission(), { wrapper: wrapperWithUser(null) });
			expect(result.current.hasAnyPermission(['admin'])).toBe(false);
		});

		it('returns false if user has no permissions array', () => {
			const { result } = renderHook(() => usePermission(), { wrapper: wrapperWithUser({ name: 'John' }) });
			expect(result.current.hasAnyPermission(['admin'])).toBe(false);
		});

		it('returns true if requested permissions array is empty or undefined', () => {
			const { result } = renderHook(() => usePermission(), {
				wrapper: wrapperWithUser({ permissions: ['view'] })
			});
			expect(result.current.hasAnyPermission([])).toBe(true);
			expect(result.current.hasAnyPermission()).toBe(true);
		});

		it('returns true if user has at least one of the requested permissions', () => {
			const { result } = renderHook(() => usePermission(), {
				wrapper: wrapperWithUser({ permissions: ['view', 'edit'] })
			});
			expect(result.current.hasAnyPermission(['admin', 'edit'])).toBe(true);
		});

		it('returns false if user has none of the requested permissions', () => {
			const { result } = renderHook(() => usePermission(), {
				wrapper: wrapperWithUser({ permissions: ['view'] })
			});
			expect(result.current.hasAnyPermission(['admin', 'edit'])).toBe(false);
		});
	});
});
