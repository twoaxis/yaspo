using Application.DTOs.Quiz;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Enums;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Api.Controllers;

[Route("quizzes")]
[ApiController]
[ServiceFilter(typeof(Filters.TenantFilter))]
public class QuizController(QuizService quizService) : ControllerBase
{
    private readonly QuizService _quizService = quizService;

	[HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetAllQuizzesInClass()
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        Enum.TryParse(User.FindFirst("type")!.Value, out UserType userType);

		var quizzes = await _quizService.GetAllQuizzes(tenant!.Id, userType, userId);

		return Ok(quizzes);

	}

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireEducator")]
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
	[Authorize(Policy = "RequireEducator")]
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
        catch (InvalidQuizException e)
        {
            return BadRequest(new { message = e.Message });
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
	[Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> UpdateQuiz([FromRoute] string id, [FromBody] UpdateQuizRequestDto request)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        try
        {
            await _quizService.UpdateQuiz(tenant!.Id, id, request);
            return Ok();
        }
        catch (InvalidQuizException e)
        {
            return BadRequest(new { message = e.Message });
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

	[HttpPost("{id}/start")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> StartQuiz([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        var studentId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}
		try
		{
			var response = await _quizService.StartQuiz(tenant!.Id, studentId, id);
			return Ok(response);
		}
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (InvalidOperationException e)
		{
			Console.WriteLine(e);
            if (e.Message == "Quiz already taken")
            {
                return Conflict();
            }
			return Forbid();
		}
		catch (QuizNotFoundException)
		{
			return NotFound();
		}
	}

	[HttpPost("{id}/submit")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> SubmitQuiz([FromRoute] string id, [FromBody] QuizSubmissionDto request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var studentId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var result = await _quizService.SubmitQuiz(tenant!.Id, studentId, id, request.Answers);
			return Ok(result);
		}
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (InvalidOperationException e)
		{
			Console.WriteLine(e);
			return Forbid();
		}
		catch (QuizNotFoundException)
		{
			return NotFound();
		}
	}

    [HttpGet("{id}/score")]
	[Authorize(Policy = "RequireStudent")]
    public async Task<IActionResult> GetQuizScore([FromRoute] string id)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        var studentId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        try
        {
            var score = await _quizService.GetQuizScore(tenant!.Id, studentId, id);
            return Ok(score);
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

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireEducator")]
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

	[HttpGet("{id}/submissions")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizSubmissions([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		try
		{
			var submissions = await _quizService.GetSubmissionsForQuiz(id, tenant!.Id);
			return Ok(submissions);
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

	[HttpGet("{id}/submissions/{submissionId}")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetSubmissionDetails([FromRoute] string id, [FromRoute] string submissionId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		try
		{
			var submission = await _quizService.GetSubmissionDetails(submissionId, id, tenant!.Id);
			return Ok(submission);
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

	[HttpGet("{id}/average-score")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizAverageScore([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		try
		{
			var averageScore = await _quizService.GetQuizAverageScore(id, tenant!.Id);
			return Ok(new { averageScore });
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
