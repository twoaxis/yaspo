export const PLAN_LIMITS = {
  BASIC: { maxStaff: 3, maxStudents: 30, allowAIQuiz: false },
  PRO: { maxStaff: 10, maxStudents: 100, allowAIQuiz: false },
  PREMIUM: { maxStaff: 20, maxStudents: 300, allowAIQuiz: true },
  STARTER: { maxStaff: 150, maxStudents: 1000, allowAIQuiz: true },
  GROWTH: { maxStaff: 300, maxStudents: 3000, allowAIQuiz: true },
  ENTERPRISE: { maxStaff: -1, maxStudents: -1, allowAIQuiz: true },
  CUSTOM: { maxStaff: -1, maxStudents: -1, allowAIQuiz: true },
};

export const hasReachedStudentLimit = (plan, currentCount) => {
    if (!plan) return false;
    const limits = PLAN_LIMITS[plan.toUpperCase()];
    if (!limits || limits.maxStudents === -1) return false;
    return currentCount >= limits.maxStudents;
};

export const hasReachedStaffLimit = (plan, currentCount) => {
    if (!plan) return false;
    const limits = PLAN_LIMITS[plan.toUpperCase()];
    if (!limits || limits.maxStaff === -1) return false;
    return currentCount >= limits.maxStaff;
};

export const isAIQuizAllowed = (plan) => {
    if (!plan) return false;
    const limits = PLAN_LIMITS[plan.toUpperCase()];
    if (!limits) return false;
    return limits.allowAIQuiz;
};
