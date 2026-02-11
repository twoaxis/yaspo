using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;

namespace Data.Repositories;

public class QuizRepository(AppDbContext appDbContext) : IQuizRepository
{
    private readonly AppDbContext _context = appDbContext;

    public async Task CreateQuiz(string id, string title, bool isPublished, string educatorId, DateTime startsAt, DateTime endsAt, int TimeLimitInMinutes, string classId, ICollection<Question> questions)
    {
        _context.Quizzes.Add(new Quiz( id, title, isPublished, educatorId, DateTime.UtcNow, startsAt, endsAt, TimeLimitInMinutes, classId, questions ));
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
        return await _context.Quizzes
            .Include(q => q.Questions)
            .ThenInclude(q => q.Answers)
			.Where(q => q.ClassId == classId)
			.FirstOrDefaultAsync(q => q.Id == id);

    }

	public async Task<Quiz?> GetQuizById(string id)
	{
		return await _context.Quizzes
			.Include(q => q.Questions)
			.ThenInclude(q => q.Answers)
			.FirstOrDefaultAsync(q => q.Id == id);

	}

	public async Task UpdateQuiz(string id, string title, bool isPublished, DateTime startsAt, DateTime endsAt, int TimeLimitInMinutes, ICollection<Question> questions)
    {
       await _context.Quizzes.Where(q => q.Id == id)
        .ExecuteUpdateAsync(q => q
            .SetProperty(q => q.Title, title)
            .SetProperty(q => q.IsPublished, isPublished)
            .SetProperty(q => q.TimeLimitInMinutes, TimeLimitInMinutes)
			.SetProperty(q => q.StartsAt, startsAt)
			.SetProperty(q => q.EndsAt, endsAt)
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
}
