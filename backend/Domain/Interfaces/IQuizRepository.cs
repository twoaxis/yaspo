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
    Task<Quiz?> GetQuizByIdAsync(string id ,string classId);
	Task<Quiz?> GetQuizByIdAsync(string id);
	Task CreateQuizAsync(string id, string title, bool isPublished, string educatorId, int TimeLimitInMinutes, string classId, ICollection<Question> questions);
    Task UpdateQuizAsync(string id, string title, bool isPublished, int TimeLimitInMinutes, ICollection<Question> questions);
    Task DeleteQuizAsync(string id);
   

   
}
