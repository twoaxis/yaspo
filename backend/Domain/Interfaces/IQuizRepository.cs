using Domain.Entities;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Domain.Interfaces;

public interface IQuizRepository
{
    Task<List<Quiz>> GetAllQuizzes(string classId);
    Task<Quiz?> GetQuizById(string id ,string classId);
	Task<Quiz?> GetQuizById(string id);
	Task CreateQuiz(string id, string title, bool isPublished, string educatorId, DateTime startsAt, DateTime endsAt, int TimeLimitInMinutes, Enums.AiGradingMode aiGradingMode, string classId, ICollection<Question> questions);
    Task UpdateQuiz(string id, string title, bool isPublished, DateTime startsAt, DateTime endsAt, int TimeLimitInMinutes, Enums.AiGradingMode aiGradingMode, ICollection<Question> questionss);
    Task DeleteQuiz(string id);
	Task AddQuizSubmission(string id, string userId, string quizId, DateTime startTime, DateTime endTime);
	Task<QuizSession?> GetQuizSession(string quizId, string userId);
	Task DeleteQuizSession(string id);
	Task AddQuizSubmission(string id, string quizId, string userId, DateTime submittedAt, int totalScore, List<QuizSubmissionAnswer> answers);
	Task<List<QuizSubmission>> GetStudentSubmissions(string studentId, string classId);
	Task<List<QuizSubmission>> GetQuizSubmissions(string quizId);
	Task<QuizSubmission?> GetSubmissionById(string submissionId);
	Task UpdateQuizSubmissionAnswerGrade(string answerId, int score, bool isGraded);
	Task UpdateQuizSubmissionTotalScore(string submissionId, int newTotalScore);
}
