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
	Task CreateQuiz(string id, string title, bool isPublished, string educatorId, DateTime startsAt, DateTime endsAt, int TimeLimitInMinutes, string classId, ICollection<Question> questions, bool autoGrade, bool showMarksAtEnd);
    Task UpdateQuiz(string id, string title, bool isPublished, DateTime startsAt, DateTime endsAt, int TimeLimitInMinutes, ICollection<Question> questions, bool autoGrade, bool showMarksAtEnd);
    Task DeleteQuiz(string id);
	Task AddQuizSubmission(string id, string userId, string quizId, DateTime startTime, DateTime endTime);
	Task<QuizSession?> GetQuizSession(string quizId, string userId);
	Task DeleteQuizSession(string id);
	Task AddQuizSubmission(string id, string quizId, string userId, DateTime submittedAt, int totalScore, bool needsManualGrading, List<QuizSubmissionAnswer> answers);
	Task<List<QuizSubmission>> GetStudentSubmissions(string studentId, string classId);
	Task<List<QuizSubmission>> GetQuizSubmissions(string quizId);
	Task<QuizSubmission?> GetSubmissionById(string submissionId);
	Task UpdateSubmission(QuizSubmission submission);

}
