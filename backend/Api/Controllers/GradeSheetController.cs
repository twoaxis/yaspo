using Api.Filters;
using Application.DTOs.GradeSheets;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Enums;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Api.Controllers;

[Route("classes/{classId}/grade-sheets")]
[ApiController]
[ServiceFilter(typeof(TenantFilter))]
public class GradeSheetController(GradeSheetService gradeSheetService) : ControllerBase
{
	public readonly GradeSheetService _gradeSheetService = gradeSheetService;

	[HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetGradeSheets([FromRoute] string classId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userType = Enum.Parse<UserType>(User.FindFirst("type")?.Value!);
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

		var gradeSheets = await _gradeSheetService.GetGradeSheets(tenant!, classId, userType, userId!);

		return Ok(gradeSheets);
	}

	[HttpGet("{id}/grade")]
	[Authorize(Policy = "RequireStudent")]
	public async Task<IActionResult> GetMyGrade([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var studentId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;

		try
		{
			var grade = await _gradeSheetService.GetStudentGradeForSheet(tenant!, classId, id, studentId);
			return Ok(grade);
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}
		catch (GradeRecordNotFoundException)
		{
			return NotFound();
		}
	}

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> GetGradeRecords([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			var gradeSheets = await _gradeSheetService.GetGradeSheetRecords(tenant!, classId, id, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

			return Ok(gradeSheets);
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}
	}

	[HttpPut]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> CreateGradeSheet([FromRoute] string classId, [FromBody] CreateGradeSheetDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var id = await _gradeSheetService.CreateGradeSheet(request.Name, tenant!, classId, request.IsVisible, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

		return StatusCode(StatusCodes.Status201Created, new {
			id
		});
	}

	[HttpPut("{id}/records")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> AddStudentRecord([FromRoute] string classId, [FromRoute] string id, [FromBody] CreateGradeRecordDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var recordId = await _gradeSheetService.AddStudentGrade(tenant!, classId, id, request.StudentId, request.Grade, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

			return StatusCode(StatusCodes.Status201Created, new
			{
				id = recordId
			});
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidUserTypeException)
		{
			return BadRequest();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}

	}

	[HttpPost("{id}/records/bulk")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> AddStudentRecords([FromRoute] string classId, [FromRoute] string id, [FromBody] List<CreateGradeRecordDTO> request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var recordIds = await _gradeSheetService.AddStudentGrades(tenant!, classId, id, request, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

			return StatusCode(StatusCodes.Status201Created, new
			{
				ids = recordIds
			});
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidUserTypeException)
		{
			return BadRequest();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}

	}

	[HttpDelete("{sheetId}/records/{recordId}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> DeleteStudentRecord([FromRoute] string classId, [FromRoute] string sheetId, [FromRoute] string recordId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _gradeSheetService.DeleteStudentRecord(tenant!, classId, sheetId, recordId, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

			return NoContent();
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidGradeSheetException)
		{
			return NotFound();
		}

	}

	[HttpPatch("{sheetId}/records/{recordId}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> UpdateStudentRecord([FromRoute] string classId, [FromRoute] string sheetId, [FromRoute] string recordId, [FromBody] SetStudentGradeDTO setStudentGradeDTO)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _gradeSheetService.UpdateStudentRecord(tenant!, classId, sheetId, recordId, setStudentGradeDTO.Grade, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

			return Ok();
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}
		catch (GradeRecordNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidGradeSheetException)
		{
			return NotFound();
		}

	}


	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> DeleteGradeSheet([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _gradeSheetService.DeleteGradeSheet(tenant!, classId, id, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

			return NoContent();
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}

	}
	[HttpPost("{id}/visible")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> SetGradeSheetVisibility([FromRoute] string classId, [FromRoute] string id, [FromBody] SetGradeSheetVisibilityDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _gradeSheetService.SetGradeSheetVisibility(tenant!, classId, id, request.IsVisible, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

			return Ok();
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}

	}
}
