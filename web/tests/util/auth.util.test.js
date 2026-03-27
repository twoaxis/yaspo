import { describe, it, expect } from 'vitest';
import sinon from 'sinon';
import { onLogout, logOut } from '../../src/util/auth.util.js';

describe('auth.util - logOut / onLogout', () => {
	it('registers and retrieves a logout callback', () => {
		const spyCallback = sinon.spy();

		onLogout(spyCallback);

		const callback = logOut();

		expect(callback).to.equal(spyCallback);

		callback();
		expect(spyCallback.calledOnce).to.be.true;
	});
});
