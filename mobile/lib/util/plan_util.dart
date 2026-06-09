class PlanUtil {
  static const Map<String, Map<String, dynamic>> planLimits = {
    'BASIC': {'maxStaff': 3, 'maxStudents': 30, 'allowAIQuiz': false},
    'PRO': {'maxStaff': 10, 'maxStudents': 100, 'allowAIQuiz': false},
    'PREMIUM': {'maxStaff': 20, 'maxStudents': 300, 'allowAIQuiz': true},
    'STARTER': {'maxStaff': 150, 'maxStudents': 1000, 'allowAIQuiz': true},
    'GROWTH': {'maxStaff': 300, 'maxStudents': 3000, 'allowAIQuiz': true},
    'ENTERPRISE': {'maxStaff': -1, 'maxStudents': -1, 'allowAIQuiz': true},
    'CUSTOM': {'maxStaff': -1, 'maxStudents': -1, 'allowAIQuiz': true},
  };

  static bool hasReachedStudentLimit(String? plan, int currentCount) {
    if (plan == null) return false;
    var limits = planLimits[plan.toUpperCase()];
    if (limits == null || limits['maxStudents'] == -1) return false;
    return currentCount >= (limits['maxStudents'] as int);
  }

  static bool hasReachedStaffLimit(String? plan, int currentCount) {
    if (plan == null) return false;
    var limits = planLimits[plan.toUpperCase()];
    if (limits == null || limits['maxStaff'] == -1) return false;
    return currentCount >= (limits['maxStaff'] as int);
  }

  static bool isAIQuizAllowed(String? plan) {
    if (plan == null) return false;
    var limits = planLimits[plan.toUpperCase()];
    if (limits == null) return false;
    return limits['allowAIQuiz'] as bool;
  }
}
