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
[ServiceFilter(typeof(TenantFilter))]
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

		var quizzes = await _quizService.GetAllQuizzes(tenant!, classId, userType, userId);

		return Ok(quizzes);

	}

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizById([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

		var quiz = await _quizService.GetQuizById(tenant!, classId, id, userId);
		return Ok(quiz);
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
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        var id = await _quizService.CreateQuiz(tenant!, classId, userId, request, userId);
        return StatusCode(StatusCodes.Status201Created, new
        {
            id
        });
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
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
        await _quizService.UpdateQuiz(tenant!, classId, id, request, userId);
        return Ok();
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
		var response = await _quizService.StartQuiz(tenant!, classId, studentId, id, studentId);
		return Ok(response);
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

		var result = await _quizService.SubmitQuiz(tenant!, classId, studentId, id, request.Answers, studentId);
		return Ok(result);
	}

    [HttpGet("{id}/score")]
	[Authorize(Policy = "RequireStudent")]
    public async Task<IActionResult> GetQuizScore([FromRoute] string classId, [FromRoute] string id)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        var studentId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        var score = await _quizService.GetQuizScore(tenant!, classId, studentId, id, studentId);
        return Ok(score);
    }

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> DeleteQuiz([FromRoute] string classId, [FromRoute] string id)
    {
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        await _quizService.DeleteQuiz(tenant!, classId, id, userId);
        return Ok();
	}

	[HttpGet("{id}/submissions")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizSubmissions([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
		var submissions = await _quizService.GetSubmissionsForQuiz(tenant!, classId, id, userId);
		return Ok(submissions);
	}

	[HttpGet("{id}/submissions/{submissionId}")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetSubmissionDetails([FromRoute] string classId, [FromRoute] string id, [FromRoute] string submissionId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
		var submission = await _quizService.GetSubmissionDetails(tenant!, classId, id, submissionId, userId);
		return Ok(submission);
	}

	[HttpGet("{id}/average-score")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizAverageScore([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
		var averageScore = await _quizService.GetQuizAverageScore(tenant!, classId, id, userId);
		return Ok(new { averageScore });
	}

	[HttpPost("generate-questions")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GenerateQuestions([FromRoute] string classId, [FromBody] GenerateQuestionsDto request)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var tenantId = User.FindFirstValue("tenant");
		var questions = await _quizService.GenerateQuestionsAsync(request, tenantId!);
		return Ok(questions);
	}
	[HttpPut("{quizId}/submissions/{submissionId}/answers/{answerId}/grade")]
	[Authorize(Policy = "RequireManageClasses")]
	public async Task<IActionResult> GradeSubmissionAnswer([FromRoute] string classId, [FromRoute] string quizId, [FromRoute] string submissionId, [FromRoute] string answerId, [FromBody] GradeSubmissionAnswerDto request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
		if (tenant == null)
		{
			return Unauthorized();
		}

		await _quizService.GradeSubmissionAnswer(tenant, classId, quizId, submissionId, answerId, request, userId);
		return Ok();
	}
}
