using Application.DTOs.Assignment;
using Application.DTOs.Tenant;
using Application.Services;
using Api.Filters;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Domain.Enums;

namespace Api.Controllers;

[Route("classes/{classId}/assignments")]
[ApiController]
[ServiceFilter(typeof(TenantFilter))]
[ServiceFilter(typeof(ClassMembershipFilter))]
public class AssignmentController(AssignmentService assignmentService) : ControllerBase
{
    public readonly AssignmentService _assignmentService = assignmentService;

    [HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
    public async Task<IActionResult> GetAssignments([FromRoute] string classId)
    {
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			var assignments = await _assignmentService.GetSingleClassAssignments(tenant!, classId, Enum.Parse<UserType>(User.FindFirst("type")?.Value!), User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

			return Ok(assignments);
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetAssignment([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
		
		try
		{
			var assignment = await _assignmentService.GetSingleClassAssignment(tenant!, classId, id, Enum.Parse<UserType>(User.FindFirst("type")?.Value!), userId);

			return Ok(assignment);
		}
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (AssignmentNotFoundException)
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
	public async Task<IActionResult> GetAssignmentSubmissions([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		try
		{
			var submissions = await _assignmentService.GetAssignmentSubmissions(tenant!, classId, id);
			return Ok(submissions);
		}
		catch (AssignmentNotFoundException)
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


	[HttpPut]
    [Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> CreateAssignment([FromRoute] string classId, [FromBody] CreateAssignmentDTO request)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        var userId = HttpContext.User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
        try
        {
            var id = await _assignmentService.CreateAssignment(tenant!, classId, request.Title, request.Description, request.MaxGrade, request.DueDate, userId, request.IsVisible);
            return StatusCode(StatusCodes.Status201Created, new { id });
        }
        catch (InvalidClassException)
        {
            return NotFound();
        }
		catch (InvalidAssignmentException)
		{
			return BadRequest(new { message = "Due date cannot be in the past" });
		}
    }

    [HttpPost("{id}")]
    [Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> UpdateAssignment([FromRoute] string classId, [FromRoute] string id, [FromBody] UpdateAssignmentDTO request)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        try
        {
            await _assignmentService.UpdateAssignment(tenant!, classId, id, request.Title, request.Description, request.DueDate, request.MaxGrade, request.IsVisible);
            return Ok();
        }
        catch (AssignmentNotFoundException)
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
		catch (InvalidAssignmentException)
		{
			return BadRequest(new { message = "Due date cannot be in the past" });
		}
    }
    [HttpDelete("{id}")]
    [Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> DeleteAssignment([FromRoute] string classId, [FromRoute] string id)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        try
        {
            await _assignmentService.DeleteAssignment(tenant!, classId, id);
            return NoContent();
        }
        catch (AssignmentNotFoundException)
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


	[HttpGet("{id}/submissions/{submissionId}/file")]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetSubmissionFile([FromRoute] string classId, [FromRoute] string id, [FromRoute] string submissionId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
		var userType = Enum.Parse<UserType>(User.FindFirst("type")?.Value!);

		try
		{
			var response = await _assignmentService.GetSubmissionFile(tenant!, classId, id, submissionId, userId, userType);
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
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}

	[HttpPut("{id}/submissions")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> SubmitAssignment([FromRoute] string classId, [FromRoute] string id, [FromBody] AssignmentSubmissionRequestDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			var response = await _assignmentService.SubmitAssignment(tenant!, classId, id, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, request.Size, request.Type);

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
        catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}
	[HttpPost("{id}/submissions/{submissionId}/grade")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GradeSubmission([FromRoute] string classId, [FromRoute] string id, [FromRoute] string submissionId, [FromBody] GradeSubmissionRequestDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _assignmentService.GradeSubmission(tenant!, classId, id, submissionId, request.Grade);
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
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}

	[HttpPost("{id}/submissions/confirm")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> ConfirmAssignment([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _assignmentService.ConfirmSubmission(tenant!, classId, id, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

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
