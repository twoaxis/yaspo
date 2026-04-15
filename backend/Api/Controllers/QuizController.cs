using Api.Filters;
using Application.DTOs.Quiz;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Enums;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Api.Controllers;

[Route("classes/{classId}/quizzes")]
[ApiController]
[ServiceFilter(typeof(Filters.TenantFilter))]
[ServiceFilter(typeof(ClassMembershipFilter))]
public class QuizController(QuizService quizService) : ControllerBase
{
    private readonly QuizService _quizService = quizService;

	[HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetAllQuizzesInClass([FromRoute] string classId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        Enum.TryParse(User.FindFirst("type")!.Value, out UserType userType);

		try
		{
			var quizzes = await _quizService.GetAllQuizzes(tenant!, classId, userType, userId);

			return Ok(quizzes);
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}

	}

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizById([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			var quiz = await _quizService.GetQuizById(tenant!, classId, id);
			return Ok(quiz);
		}
		catch (QuizNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}


	[HttpPut]
	[Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> CreateQuiz([FromRoute] string classId, [FromBody] QuizRequestDto request)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        try
        {
            var educatorId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

            var id = await _quizService.CreateQuiz(tenant!, classId, educatorId, request);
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
		catch (InvalidClassException)
		{
			return NotFound();
		}
    }

    [HttpPatch("{id}")]
	[Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> UpdateQuiz([FromRoute] string classId, [FromRoute] string id, [FromBody] UpdateQuizRequestDto request)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        try
        {
            await _quizService.UpdateQuiz(tenant!, classId, id, request);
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
		catch (InvalidClassException)
		{
			return NotFound();
		}
    }

	[HttpPost("{id}/start")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> StartQuiz([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        var studentId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}
		try
		{
			var response = await _quizService.StartQuiz(tenant!, classId, studentId, id);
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
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}

	[HttpPost("{id}/submit")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> SubmitQuiz([FromRoute] string classId, [FromRoute] string id, [FromBody] QuizSubmissionDto request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var studentId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var result = await _quizService.SubmitQuiz(tenant!, classId, studentId, id, request.Answers);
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
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}

    [HttpGet("{id}/score")]
	[Authorize(Policy = "RequireStudent")]
    public async Task<IActionResult> GetQuizScore([FromRoute] string classId, [FromRoute] string id)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        var studentId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        try
        {
            var score = await _quizService.GetQuizScore(tenant!, classId, studentId, id);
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
		catch (InvalidClassException)
		{
			return NotFound();
		}
    }

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> DeleteQuiz([FromRoute] string classId, [FromRoute] string id)
    {
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
        {
       
            await _quizService.DeleteQuiz(tenant!, classId, id);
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
		catch (InvalidClassException)
		{
			return NotFound();
		}


	}

	[HttpGet("{id}/submissions")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizSubmissions([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		try
		{
			var submissions = await _quizService.GetSubmissionsForQuiz(tenant!, classId, id);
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
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}

	[HttpGet("{id}/submissions/{submissionId}")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetSubmissionDetails([FromRoute] string classId, [FromRoute] string id, [FromRoute] string submissionId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		try
		{
			var submission = await _quizService.GetSubmissionDetails(tenant!, classId, id, submissionId);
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
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}

	[HttpGet("{id}/average-score")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizAverageScore([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		try
		{
			var averageScore = await _quizService.GetQuizAverageScore(tenant!, classId, id);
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
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}
}
