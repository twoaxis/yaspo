using Application.DTOs.Quiz;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Entities;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Api.Controllers
{
    [Route("quizzes")]
    [ApiController]
    [Authorize(Policy = "RequireEducator")]
    [ServiceFilter(typeof(Filters.TenantFilter))]
    public class QuizController(QuizService quizService) : ControllerBase
    {
        private readonly QuizService _quizService = quizService;

		[HttpGet]
		public async Task<IActionResult> GetAllQuizzesInClass()
		{
			var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

			if (tenant == null)
			{
				return Forbid();
			}

			var quizzes = _quizService.GetAllQuizzes(tenant.Id);

			return Ok(quizzes);

		}

		[HttpGet("{id}")]

		public async Task<IActionResult> GetQuizById([FromRoute] string id)
		{
			var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
			if (tenant == null)
			{
				return Forbid();
			}
			try
			{
				var quiz = await _quizService.GetQuizByIdAsync(id ,tenant.Id);
				return Ok(quiz);
			}
			catch (QuizNotFoundException)
			{
				return NotFound();
			}
		}


		[HttpPut]
        public async Task<IActionResult> CreateQuiz([FromBody] QuizRequestDto request)
        {
            var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

            if (tenant == null)
            {
                return Forbid();
            }

            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var educatorId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

                var questions = request.Questions.Select(q => new Question
                {
                    Title = q.Title,
                    CorrectAnswerIndex = q.CorrectAnswer,
                    Answers = q.Answers.Select(answerText => new Answer
                    {
                        Text = answerText.Text
                    }).ToList()
                }).ToList();

                var result = await _quizService.CreateQuiz(tenant.Id, request.Title, request.IsPublished, educatorId, request.TimeLimitInMinutes, questions);
                return Ok(result);
            }
            catch (UnauthorizedAccessException)
            {
                return Forbid();
            }
            catch (InvalidOperationException)
            {
                return BadRequest();
            }
            catch (OutOfRangeException)
            {
                return BadRequest();
            }
        }

        [HttpPatch("{id}")]
        public async Task<IActionResult> UpdateQuiz([FromRoute] string id, [FromBody] UpdateQuizRequestDto request)
        {
            var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
            if (tenant == null)
            {
                return Forbid();
            }
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }
            try
            {
                var educatorId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
                var questions = request.Questions.Select(q => new Question
                {
                    Title = q.Title,
                    CorrectAnswerIndex = q.CorrectAnswer,
                    Answers = q.Answers.Select(answerText => new Answer
                    {
                        Text = answerText.Text
                    }).ToList()
                }).ToList();
                await _quizService.UpdateQuiz(id, request.Title, request.IsPublished, educatorId, request.TimeLimitInMinutes, questions);
                return Ok();
            }
            catch (UnauthorizedAccessException)
            {
                return Forbid();
            }
            catch (InvalidOperationException)
            {
                return Conflict();
            }
            catch (QuizNotFoundException)
            {
                return NotFound();
            }
            catch (OutOfRangeException)
            {
                return BadRequest();
            }
        }

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteQuiz([FromRoute] string id)
        {
            var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
            if (tenant == null)
            {
                return Forbid();
            }
            try
            {
                var educatorId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
                await _quizService.DeleteQuiz(id, educatorId);
                return Ok();
            }
            catch (UnauthorizedAccessException)
            {
                return Forbid();
            }
            catch (QuizNotFoundException)
            {
                return NotFound();
            }

        }
    }
}
