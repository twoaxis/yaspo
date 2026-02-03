using Application.DTOs.Quiz;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Entities;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Api.Controllers;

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

		var quizzes = await _quizService.GetAllQuizzes(tenant!.Id);

		return Ok(quizzes);

	}

	[HttpGet("{id}")]
	public async Task<IActionResult> GetQuizById([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			var quiz = await _quizService.GetQuizById(id, tenant!.Id);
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

        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        try
        {
            var educatorId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

            var id = await _quizService.CreateQuiz(tenant!.Id, educatorId, request);
			return StatusCode(StatusCodes.Status201Created, new
			{
				id
			});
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
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        try
        {
            var educatorId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
            await _quizService.UpdateQuiz(id, educatorId, request);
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

		try
        {
       
            await _quizService.DeleteQuiz(id, tenant!.Id);
            return Ok();
        }
        catch (QuizNotFoundException)
        {
            return NotFound();
        }
		catch (InvalidTenantException)
		{
			return NotFound();
		}


	}
}
