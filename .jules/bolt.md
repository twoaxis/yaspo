## 2025-05-01 - Derived state recalculation overhead
**Learning:** The application had several instances where filtered arrays (e.g., `filteredStudents`, `upcomingQuizzes`) were recalculated on every render, causing O(n) array operations. For `quizzes`, multiple filter passes were performed unnecessarily.
**Action:** Use `useMemo` to cache derived state lists and consolidate multiple `.filter()` iterations into a single loop using `.forEach()` to improve render performance.
