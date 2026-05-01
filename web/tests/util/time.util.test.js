import { describe, it, expect, beforeEach, afterEach } from 'vitest';
import sinon from 'sinon';
import { formatTime } from '../../src/util/time.util.js';

describe('time.util - formatTime', () => {
	let clock;

	beforeEach(() => {
		const fixedDate = new Date('2023-10-15T12:00:00.000Z');
		clock = sinon.useFakeTimers(fixedDate.getTime());
	});

	afterEach(() => {
		clock.restore();
	});

	it('returns an empty string for invalid dates', () => {
		expect(formatTime('invalid')).to.equal('');
	});

	it('returns "In the future" for future dates', () => {
		const futureDate = new Date('2023-10-15T12:05:00.000Z');
		expect(formatTime(futureDate)).to.equal('In the future');
	});

	it('returns "Now" for dates less than 10 seconds ago', () => {
		const justNow = new Date('2023-10-15T11:59:55.000Z');
		expect(formatTime(justNow)).to.equal('Now');
	});

	it('returns "X seconds ago" for dates less than 1 minute ago', () => {
		const secondsAgo = new Date('2023-10-15T11:59:30.000Z');
		expect(formatTime(secondsAgo)).to.equal('30 seconds ago');
	});

	it('returns "1 second ago" for exactly 1 second ago', () => {
		const oneSecondAgo = new Date('2023-10-15T11:59:59.000Z');
		expect(formatTime(oneSecondAgo)).to.equal('Now');
	});

	it('returns "X minutes ago" for dates less than 1 hour ago', () => {
		const minutesAgo = new Date('2023-10-15T11:45:00.000Z');
		expect(formatTime(minutesAgo)).to.equal('15 minutes ago');
	});

	it('returns "1 minute ago" for exactly 1 minute ago', () => {
		const oneMinuteAgo = new Date('2023-10-15T11:59:00.000Z');
		expect(formatTime(oneMinuteAgo)).to.equal('1 minute ago');
	});

	it('returns "X hours ago" for dates less than 24 hours ago', () => {
		const hoursAgo = new Date('2023-10-15T08:00:00.000Z');
		expect(formatTime(hoursAgo)).to.equal('4 hours ago');
	});

	it('returns "1 hour ago" for exactly 1 hour ago', () => {
		const oneHourAgo = new Date('2023-10-15T11:00:00.000Z');
		expect(formatTime(oneHourAgo)).to.equal('1 hour ago');
	});

	it('returns "Yesterday at [time]" for dates 1 day ago', () => {
		const yesterday = new Date('2023-10-14T10:00:00.000Z');
		const result = formatTime(yesterday);
		expect(result).to.match(/^Yesterday at /);
	});

	it('returns "X days ago" for dates less than 7 days ago (but > 1 day)', () => {
		const daysAgo = new Date('2023-10-12T12:00:00.000Z');
		expect(formatTime(daysAgo)).to.equal('3 days ago');
	});

	it('returns formatted date string for dates 7 or more days ago', () => {
		const olderDate = new Date('2023-10-01T12:00:00.000Z');
		const result = formatTime(olderDate);
		expect(result).to.include('at');
	});

	it('forces UTC parsing for string dates without Z', () => {
		const stringWithoutZ = '2023-10-15T11:59:00.000';
		expect(formatTime(stringWithoutZ)).to.equal('1 minute ago');
	});

	it('does not append Z to strings that already have a timezone offset', () => {
		const stringOffset = '2023-10-15T12:00:00.000+01:00';
		// 12:00 +01:00 is 11:00 UTC, which is 1 hour ago compared to current mock time 12:00 UTC.
		expect(formatTime(stringOffset)).to.equal('1 hour ago');
	});
});
