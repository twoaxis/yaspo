using Application.DTOs.Assignment;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Domain.Enums;

namespace Api.Controllers;

[Route("classes/{classId}/assignments")]
[ApiController]
public class AssignmentController(AssignmentService assignmentService) : ControllerBase
{
    public readonly AssignmentService _assignmentService = assignmentService;

    [HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
    public async Task<IActionResult> GetAssignments([FromRoute] string classId)
    {var assignments = await _assignmentService.GetAssignments(classId, Enum.Parse<UserType>(User.FindFirst("type")?.Value!), User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

		return Ok(assignments);
	}

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetAssignment([FromRoute] string classId, [FromRoute] string id)
	{var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
		
		try
		{
			var assignment = await _assignmentService.GetAssignment(classId, id, Enum.Parse<UserType>(User.FindFirst("type")?.Value!), userId);

			return Ok(assignment);
		}
		catch (AssignmentNotFoundException)
		{
			return NotFound();
		}
	}

	[HttpGet("{id}/submissions")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetAssignmentSubmissions([FromRoute] string classId, [FromRoute] string id)
	{var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
		try
		{
			var submissions = await _assignmentService.GetAssignmentSubmissions(classId, id, userId);
			return Ok(submissions);
		}
		catch (AssignmentNotFoundException)
		{
			return NotFound();
		}
	}


	[HttpPut]
    [Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> CreateAssignment([FromRoute] string classId, [FromBody] CreateAssignmentDTO request)
    {if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        var userId = HttpContext.User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
        try
        {
            var id = await _assignmentService.CreateAssignment(classId, request.Title, request.Description, request.MaxGrade, request.DueDate, userId, request.IsVisible);
            return StatusCode(StatusCodes.Status201Created, new { id });
        }
		catch (InvalidAssignmentException)
		{
			return BadRequest();
		}
    }

    [HttpPost("{id}")]
    [Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> UpdateAssignment([FromRoute] string classId, [FromRoute] string id, [FromBody] UpdateAssignmentDTO request)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
        try
        {
            await _assignmentService.UpdateAssignment(classId, id, request.Title, request.Description, request.DueDate, request.MaxGrade, request.IsVisible, userId);
            return Ok();
        }
        catch (AssignmentNotFoundException)
        {
            return NotFound();
        }
		catch (InvalidAssignmentException)
		{
			return BadRequest();
		}
    }
    [HttpDelete("{id}")]
    [Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> DeleteAssignment([FromRoute] string classId, [FromRoute] string id)
    {var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
        try
        {
            await _assignmentService.DeleteAssignment(classId, id, userId);
            return NoContent();
        }
        catch (AssignmentNotFoundException)
        {
            return NotFound();
        }
    }


	[HttpGet("{id}/submissions/{submissionId}/file")]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetSubmissionFile([FromRoute] string classId, [FromRoute] string id, [FromRoute] string submissionId)
	{var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
		var userType = Enum.Parse<UserType>(User.FindFirst("type")?.Value!);

		try
		{
			var response = await _assignmentService.GetSubmissionFile(classId, id, submissionId, userId, userType);
			return Ok(response);
		}
		catch (AssignmentNotFoundException)
		{
			return NotFound();
		}
		catch (AssignmentSubmissionNotFoundException)
		{
			return NotFound();
		}
	}

	[HttpPut("{id}/submissions")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> SubmitAssignment([FromRoute] string classId, [FromRoute] string id, [FromBody] AssignmentSubmissionRequestDTO request)
	{try
		{
			var response = await _assignmentService.SubmitAssignment(classId, id, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, request.Size, request.Type);

			return StatusCode(StatusCodes.Status201Created, response);
		}
		catch (InvalidFileException)
		{
			return BadRequest();
		}
		catch (AssignmentDueDatePassedException)
		{
			return Forbid();
		}
		catch (AssignmentNotFoundException)
		{
			return NotFound();
		}
	}
	[HttpPost("{id}/submissions/{submissionId}/grade")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GradeSubmission([FromRoute] string classId, [FromRoute] string id, [FromRoute] string submissionId, [FromBody] GradeSubmissionRequestDTO request)
	{var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;

		try
		{
			await _assignmentService.GradeSubmission(classId, id, submissionId, request.Grade, userId);
			return Ok();
		}
		catch (AssignmentNotFoundException)
		{
			return NotFound();
		}
		catch (AssignmentSubmissionNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidGradeException)
		{
			return BadRequest(new { message = "Invalid grade." });
		}
	}

	[HttpPost("{id}/submissions/confirm")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> ConfirmAssignment([FromRoute] string classId, [FromRoute] string id)
	{try
		{
			await _assignmentService.ConfirmSubmission(classId, id, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

			return Ok();
		}
		catch (AssignmentSubmissionAlreadyExists)
		{
			return Forbid();
		}
		catch (AssignmentSubmissionNotFoundException)
		{
			return Forbid();
		}
		catch (AssignmentNotFoundException)
		{
			return NotFound();
		}
	}
}
