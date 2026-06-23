using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class QuizRepository(AppDbContext appDbContext) : IQuizRepository
{
    private readonly AppDbContext _context = appDbContext;

    public async Task CreateQuiz(string id, string title, bool isPublished, string educatorId, DateTime startsAt, DateTime endsAt, int TimeLimitInMinutes, string classId, ICollection<Question> questions, bool autoGrade, bool showMarksAtEnd)
    {
        _context.Quizzes.Add(new Quiz( id, title, isPublished, educatorId, DateTime.UtcNow, startsAt, endsAt, TimeLimitInMinutes, classId, questions, autoGrade, showMarksAtEnd ));
        await _context.SaveChangesAsync();

    }

    public async Task<List<Quiz>> GetAllQuizzes(string classId)
    {
        return await _context.Quizzes
			.Include(x => x.Questions)
			.Where(q => q.ClassId == classId)
			.ToListAsync();
    }

    public async Task<Quiz?> GetQuizById(string id, string classId)
    {
        var quiz = await _context.Quizzes
            .Include(q => q.Questions)
            .ThenInclude(q => q.Answers)
			.Where(q => q.ClassId == classId)
			.FirstOrDefaultAsync(q => q.Id == id);
		
		if (quiz != null)
		{
			foreach (var question in quiz.Questions)
			{
				question.Answers = question.Answers.OrderBy(a => a.Order).ToList();
			}
		}
		
		return quiz;
    }

	public async Task<Quiz?> GetQuizById(string id)
	{
		var quiz = await _context.Quizzes
			.Include(q => q.Questions)
			.ThenInclude(q => q.Answers)
			.FirstOrDefaultAsync(q => q.Id == id);
		
		if (quiz != null)
		{
			foreach (var question in quiz.Questions)
			{
				question.Answers = question.Answers.OrderBy(a => a.Order).ToList();
			}
		}
		
		return quiz;
	}

	public async Task UpdateQuiz(string id, string title, bool isPublished, DateTime startsAt, DateTime endsAt, int TimeLimitInMinutes, ICollection<Question> questions, bool autoGrade, bool showMarksAtEnd)
    {
       await _context.Quizzes.Where(q => q.Id == id)
        .ExecuteUpdateAsync(q => q
            .SetProperty(q => q.Title, title)
            .SetProperty(q => q.IsPublished, isPublished)
            .SetProperty(q => q.TimeLimitInMinutes, TimeLimitInMinutes)
			.SetProperty(q => q.StartsAt, startsAt)
			.SetProperty(q => q.EndsAt, endsAt)
            .SetProperty(q => q.AutoGrade, autoGrade)
            .SetProperty(q => q.ShowMarksAtEnd, showMarksAtEnd)
		);

        _context.Questions.RemoveRange(
            _context.Questions.Where(q => q.QuizId == id)
        );
        
        await _context.Questions.AddRangeAsync(questions);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteQuiz(string id)
    {
         await _context.Quizzes
            .Where(q => q.Id == id)
            .ExecuteDeleteAsync();

    }

	public async Task AddQuizSubmission(string id, string quizId, string userId, DateTime startTime, DateTime endTime)
	{
		_context.QuizSessions.Add(new QuizSession(id, quizId, userId, startTime, endTime));
		await _context.SaveChangesAsync();
	}

	public async Task<QuizSession?> GetQuizSession(string quizId, string userId)
	{
		return await _context.QuizSessions.FirstOrDefaultAsync(qs => qs.QuizId == quizId && qs.UserId == userId);
	}
	public async Task DeleteQuizSession(string id)
	{
		await _context.QuizSessions.Where(qs => qs.Id == id).ExecuteDeleteAsync();
	}
	public async Task AddQuizSubmission(string id, string quizId, string userId, DateTime submittedAt, int totalScore, bool needsManualGrading, List<QuizSubmissionAnswer> answers)
	{
		var submission = new QuizSubmission
		{
			Id = id,
			QuizId = quizId,
			UserId = userId,
			SubmittedAt = submittedAt,
			TotalScore = totalScore,
			NeedsManualGrading = needsManualGrading,
			Answers = answers
		};
		await _context.QuizSubmissions.AddAsync(submission);
		await _context.SaveChangesAsync();
	}

	public async Task<List<QuizSubmission>> GetStudentSubmissions(string studentId, string classId)
	{
		return await _context.QuizSubmissions
			.Include(qs => qs.Quiz)
			.Where(qs => qs.UserId == studentId && qs.Quiz.ClassId == classId)
			.ToListAsync();
	}

	public async Task<List<QuizSubmission>> GetQuizSubmissions(string quizId)
	{
		return await _context.QuizSubmissions
			.Include(qs => qs.User)
			.Where(qs => qs.QuizId == quizId)
			.ToListAsync();
	}

	public async Task<QuizSubmission?> GetSubmissionById(string submissionId)
	{
		return await _context.QuizSubmissions
			.Include(qs => qs.User)
			.Include(qs => qs.Answers)
			.Include(qs => qs.Quiz)
			.FirstOrDefaultAsync(qs => qs.Id == submissionId);
	}

	public async Task UpdateSubmission(QuizSubmission submission)
	{
		_context.QuizSubmissions.Update(submission);
		await _context.SaveChangesAsync();
	}
}
