using Application.DTOs.Quiz;
using Application.Services;
using Domain.Enums;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Api.Controllers;

[Route("classes/{classId}/quizzes")]
[ApiController]
public class QuizController(QuizService quizService) : ControllerBase
{
    private readonly QuizService _quizService = quizService;

	[HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetAllQuizzesInClass([FromRoute] string classId)
	{
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        Enum.TryParse(User.FindFirst("type")!.Value, out UserType userType);

		var quizzes = await _quizService.GetAllQuizzes(classId, userType, userId);

		return Ok(quizzes);

	}

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizById([FromRoute] string classId, [FromRoute] string id)
	{
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

		var quiz = await _quizService.GetQuizById(classId, id, userId);
		return Ok(quiz);
	}


	[HttpPut]
	[Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> CreateQuiz([FromRoute] string classId, [FromBody] QuizRequestDto request)
    {
		if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        var id = await _quizService.CreateQuiz(classId, userId, request, userId);
        return StatusCode(StatusCodes.Status201Created, new
        {
            id
        });
    }

    [HttpPatch("{id}")]
	[Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> UpdateQuiz([FromRoute] string classId, [FromRoute] string id, [FromBody] UpdateQuizRequestDto request)
    {
		if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
        await _quizService.UpdateQuiz(classId, id, request, userId);
        return Ok();
    }

	[HttpPost("{id}/start")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> StartQuiz([FromRoute] string classId, [FromRoute] string id)
	{
		var studentId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}
		var response = await _quizService.StartQuiz(classId, studentId, id, studentId);
		return Ok(response);
	}

	[HttpPost("{id}/submit")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> SubmitQuiz([FromRoute] string classId, [FromRoute] string id, [FromBody] QuizSubmissionDto request)
	{
		var studentId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var result = await _quizService.SubmitQuiz(classId, studentId, id, request.Answers, studentId);
		return Ok(result);
	}

    [HttpGet("{id}/score")]
	[Authorize(Policy = "RequireStudent")]
    public async Task<IActionResult> GetQuizScore([FromRoute] string classId, [FromRoute] string id)
    {
		var studentId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        var score = await _quizService.GetQuizScore(classId, studentId, id, studentId);
        return Ok(score);
    }

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> DeleteQuiz([FromRoute] string classId, [FromRoute] string id)
    {
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

        await _quizService.DeleteQuiz(classId, id, userId);
        return Ok();
	}

	[HttpGet("{id}/submissions")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizSubmissions([FromRoute] string classId, [FromRoute] string id)
	{
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
		var submissions = await _quizService.GetSubmissionsForQuiz(classId, id, userId);
		return Ok(submissions);
	}

	[HttpGet("{id}/submissions/{submissionId}")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetSubmissionDetails([FromRoute] string classId, [FromRoute] string id, [FromRoute] string submissionId)
	{
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
		var submission = await _quizService.GetSubmissionDetails(classId, id, submissionId, userId);
		return Ok(submission);
	}

	[HttpGet("{id}/average-score")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetQuizAverageScore([FromRoute] string classId, [FromRoute] string id)
	{
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;
		var averageScore = await _quizService.GetQuizAverageScore(classId, id, userId);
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
		var questions = await _quizService.GenerateQuestionsAsync(request);
		return Ok(questions);
	}

	[HttpPost("{id}/submissions/{submissionId}/grade")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GradeSubmission([FromRoute] string classId, [FromRoute] string id, [FromRoute] string submissionId, [FromBody] GradeSubmissionDto request)
	{
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)!.Value;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		await _quizService.GradeSubmission(classId, id, submissionId, request, userId);
		return Ok();
	}
}
