import { describe, it, expect } from 'vitest';
import { isAIQuizAllowed, hasReachedStudentLimit, hasReachedStaffLimit } from '../../src/util/plan.util.js';

describe('plan.util.js', () => {
    describe('isAIQuizAllowed', () => {
        it('returns false for plans that do not allow AI quizzes', () => {
            expect(isAIQuizAllowed('BASIC')).toBe(false);
            expect(isAIQuizAllowed('PRO')).toBe(false);
        });

        it('returns true for plans that allow AI quizzes', () => {
            expect(isAIQuizAllowed('PREMIUM')).toBe(true);
            expect(isAIQuizAllowed('STARTER')).toBe(true);
            expect(isAIQuizAllowed('GROWTH')).toBe(true);
            expect(isAIQuizAllowed('ENTERPRISE')).toBe(true);
            expect(isAIQuizAllowed('CUSTOM')).toBe(true);
        });

        it('returns false for invalid inputs', () => {
            expect(isAIQuizAllowed('UNKNOWN_PLAN')).toBe(false);
        });

        it('returns false for falsy inputs', () => {
            expect(isAIQuizAllowed(null)).toBe(false);
            expect(isAIQuizAllowed(undefined)).toBe(false);
            expect(isAIQuizAllowed('')).toBe(false);
        });
    });

    describe('hasReachedStudentLimit', () => {
        it('returns true when current count is greater than or equal to limit', () => {
            expect(hasReachedStudentLimit('BASIC', 30)).toBe(true);
            expect(hasReachedStudentLimit('BASIC', 31)).toBe(true);
        });

        it('returns false when current count is less than limit', () => {
            expect(hasReachedStudentLimit('BASIC', 29)).toBe(false);
            expect(hasReachedStudentLimit('BASIC', 0)).toBe(false);
        });

        it('returns false when plan has unlimited (-1) students', () => {
            expect(hasReachedStudentLimit('ENTERPRISE', 9999)).toBe(false);
            expect(hasReachedStudentLimit('CUSTOM', 100000)).toBe(false);
        });

        it('returns false for invalid inputs', () => {
            expect(hasReachedStudentLimit('UNKNOWN_PLAN', 10)).toBe(false);
        });

        it('returns false for falsy inputs', () => {
            expect(hasReachedStudentLimit(null, 10)).toBe(false);
            expect(hasReachedStudentLimit(undefined, 10)).toBe(false);
            expect(hasReachedStudentLimit('', 10)).toBe(false);
        });
    });

    describe('hasReachedStaffLimit', () => {
        it('returns true when current count is greater than or equal to limit', () => {
            expect(hasReachedStaffLimit('BASIC', 3)).toBe(true);
            expect(hasReachedStaffLimit('BASIC', 4)).toBe(true);
        });

        it('returns false when current count is less than limit', () => {
            expect(hasReachedStaffLimit('BASIC', 2)).toBe(false);
            expect(hasReachedStaffLimit('BASIC', 0)).toBe(false);
        });

        it('returns false when plan has unlimited (-1) staff', () => {
            expect(hasReachedStaffLimit('ENTERPRISE', 9999)).toBe(false);
            expect(hasReachedStaffLimit('CUSTOM', 100000)).toBe(false);
        });

        it('returns false for invalid inputs', () => {
            expect(hasReachedStaffLimit('UNKNOWN_PLAN', 10)).toBe(false);
        });

        it('returns false for falsy inputs', () => {
            expect(hasReachedStaffLimit(null, 10)).toBe(false);
            expect(hasReachedStaffLimit(undefined, 10)).toBe(false);
            expect(hasReachedStaffLimit('', 10)).toBe(false);
        });
    });
});
