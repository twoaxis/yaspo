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
	Task CreateQuiz(string id, string title, bool isPublished, string educatorId, int TimeLimitInMinutes, string classId, ICollection<Question> questions);
    Task UpdateQuiz(string id, string title, bool isPublished, int TimeLimitInMinutes, ICollection<Question> questions);
    Task DeleteQuiz(string id);
   

   
}
