using Api.Filters;
using Application.DTOs.GradeSheets;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Controllers;

[Route("grade-sheet")]
[ApiController]
[ServiceFilter(typeof(TenantFilter))]
public class GradeSheetController(GradeSheetService gradeSheetService) : ControllerBase
{
	public readonly GradeSheetService _gradeSheetService = gradeSheetService;

	[HttpGet]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetGradeSheets()
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		var gradeSheets = await _gradeSheetService.GetSingleClassGradeSheets(tenant!.Id);

		return Ok(gradeSheets);
	}

	[HttpPut]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> CreateGradeSheet([FromBody] CreateGradeSheetDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var id = await _gradeSheetService.CreateSingleClassGradeSheet(request.Name, tenant!.Id, request.IsVisible);

		return StatusCode(StatusCodes.Status201Created, new {
			id
		});
	}

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> DeleteGradeSheet([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _gradeSheetService.DeleteSingleClassGradeSheet(id, tenant!.Id);

			return NoContent();
		}
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}

	}
	[HttpPost("{id}/visible")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> SetGradeSheetVisibility([FromRoute] string id, [FromBody] SetGradeSheetVisibilityDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _gradeSheetService.SetSingleClassGradeSheetVisibility(id, tenant!.Id, request.IsVisible);

			return Ok();
		}
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}

	}
}
