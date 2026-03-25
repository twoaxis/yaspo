import { describe, it, expect, vi } from 'vitest';
import { decodeToken } from '../../src/util/token.util.js';

// Since jwt-decode handles the actual decoding, we just want to ensure
// that decodeToken calls jwtDecode correctly and returns the result.
// Let's mock the 'jwt-decode' module.

vi.mock('jwt-decode', () => ({
	jwtDecode: (token) => {
		if (token === 'valid.token.string') {
			return { sub: 'user123', exp: 9999999999 };
		}
		throw new Error('Invalid token');
	}
}));

describe('token.util - decodeToken', () => {
	it('returns decoded object for valid token', () => {
		const result = decodeToken('valid.token.string');
		expect(result).to.deep.equal({ sub: 'user123', exp: 9999999999 });
	});

	it('throws an error for invalid token', () => {
		expect(() => decodeToken('invalid.token.string')).to.throw('Invalid token');
	});
});
