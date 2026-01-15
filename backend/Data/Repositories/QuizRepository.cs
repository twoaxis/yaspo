using Domain.Entities;
using Domain.Interfaces;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Data.Repositories;

public class QuizRepository(AppDbContext appDbContext) : IQuizRepository
{
    private readonly AppDbContext _context = appDbContext;

    public async Task CreateQuizAsync(string id, string title, bool isPublished, string educatorId, int TimeLimitInMinutes, string classId, ICollection<Question> questions)
    {
        _context.Quizzes.Add(new Quiz( id, title, isPublished, educatorId, DateTime.UtcNow, TimeLimitInMinutes, classId, questions ));
        await _context.SaveChangesAsync();

    }

    public async Task<List<Quiz>> GetAllQuizzes(string classId)
    {
        return await _context.Quizzes
			.Where(q => q.ClassId == classId)
			.ToListAsync();
    }

    public async Task<Quiz?> GetQuizByIdAsync(string id,string classId)
    {
        return await _context.Quizzes
            .Include(q => q.Questions)
             .ThenInclude(q => q.Answers)
			.Where(q => q.ClassId == classId)
			.FirstOrDefaultAsync(q => q.Id == id);

    }

	public async Task<Quiz?> GetQuizByIdAsync(string id)
	{
		return await _context.Quizzes
			.Include(q => q.Questions)
			 .ThenInclude(q => q.Answers)
			.FirstOrDefaultAsync(q => q.Id == id);

	}

	public async Task UpdateQuizAsync(string id, string title, bool isPublished, int TimeLimitInMinutes, ICollection<Question> questions)
    {
       await _context.Quizzes.Where(q => q.Id == id)
        .ExecuteUpdateAsync(q => q
            .SetProperty(q => q.Title, title)
            .SetProperty(q => q.IsPublished, isPublished)
            .SetProperty(q => q.TimeLimitInMinutes, TimeLimitInMinutes)
        );

        _context.Questions.RemoveRange(
            _context.Questions.Where(q => q.QuizId == id)
        );
        
        await _context.Questions.AddRangeAsync(questions);
        await _context.SaveChangesAsync();
    }

    public async Task DeleteQuizAsync(string id)
    {
         await _context.Quizzes
            .Where(q => q.Id == id)
            .ExecuteDeleteAsync();

    }

   

   
}
