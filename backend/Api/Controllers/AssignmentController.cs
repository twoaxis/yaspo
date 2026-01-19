using Application.DTOs.Assignment;
using Application.DTOs.Tenant;
using Application.Services;
using Api.Filters;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using System.Collections.Generic;
using System.Security.Claims;

namespace Api.Controllers;

[Route("assignments")]
[ApiController]
[ServiceFilter(typeof(TenantFilter))]
public class AssignmentController(AssignmentService assignmentService) : ControllerBase
{
    public readonly AssignmentService _assignmentService = assignmentService;

    [HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
    public async Task<IActionResult> GetAssignments()
    {
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		var assignments = await _assignmentService.GetSingleClassAssignments(tenant!.Id);

		return Ok(assignments);
	}


	[HttpPut]
    [Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> CreateAssignment([FromBody] CreateAssignmentDTO request)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        var userId = HttpContext.User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
        var id = await _assignmentService.CreateAssignment(tenant!.Id, request.Title, request.Description, request.MaxGrade, request.DueDate, userId);
        return StatusCode(StatusCodes.Status201Created, new { id });
    }

    [HttpPost("{id}")]
    [Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> UpdateAssignment([FromRoute] string id, [FromBody] UpdateAssignmentDTO request)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        var userId = HttpContext.User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
        try
        {
            await _assignmentService.UpdateAssignment(tenant!.Id, id, request.Title, request.Description, request.DueDate, request.MaxGrade, userId);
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
    }
    [HttpDelete("{id}")]
    [Authorize(Policy = "RequireEducator")]
    public async Task<IActionResult> DeleteAssignment([FromRoute] string id)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
        try
        {
            await _assignmentService.DeleteAssignment(tenant!.Id, id);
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
    }
}
