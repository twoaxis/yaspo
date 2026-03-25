import { describe, it, expect } from 'vitest';
import sinon from 'sinon';
import { onLogout, logOut } from '../../src/util/auth.util.js';

describe('auth.util - logOut / onLogout', () => {
	it('registers and retrieves a logout callback', () => {
		const spyCallback = sinon.spy();

		// Initially, it should be null (or whatever previous state, but let's test assignment)
		onLogout(spyCallback);

		// Now retrieve it
		const callback = logOut();

		expect(callback).to.equal(spyCallback);

		// Should be callable
		callback();
		expect(spyCallback.calledOnce).to.be.true;
	});
});
