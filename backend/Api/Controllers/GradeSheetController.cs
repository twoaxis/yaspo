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
[ServiceFilter(typeof(ClassMembershipFilter))]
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

		try
		{
			var gradeSheets = await _gradeSheetService.GetSingleClassGradeSheets(tenant!, classId, userType, userId!);

			return Ok(gradeSheets);
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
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
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (InvalidClassException)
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
			var gradeSheets = await _gradeSheetService.GetGradeSheetRecords(tenant!, classId, id);

			return Ok(gradeSheets);
		}
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidClassException)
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

		try
		{
			var id = await _gradeSheetService.CreateSingleClassGradeSheet(request.Name, tenant!, classId, request.IsVisible);

			return StatusCode(StatusCodes.Status201Created, new {
				id
			});
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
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
			var recordId = await _gradeSheetService.AddSingleClassStudentGrade(tenant!, classId, id, request.StudentId, request.Grade);

			return StatusCode(StatusCodes.Status201Created, new
			{
				id = recordId
			});
		}
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidUserTypeException)
		{
			return NotFound();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidClassException)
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
			var recordIds = await _gradeSheetService.AddSingleClassStudentGrades(tenant!, classId, id, request);

			return StatusCode(StatusCodes.Status201Created, new
			{
				ids = recordIds
			});
		}
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (GradeSheetNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidUserTypeException)
		{
			return NotFound();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidClassException)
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
			await _gradeSheetService.DeleteStudentRecord(tenant!, classId, sheetId, recordId);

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
		catch (GradeRecordNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidGradeSheetException)
		{
			return NotFound();
		}
		catch (InvalidClassException)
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
			await _gradeSheetService.UpdateStudentRecord(tenant!, classId, sheetId, recordId, setStudentGradeDTO.Grade);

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
		catch (GradeRecordNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidGradeSheetException)
		{
			return NotFound();
		}
		catch (InvalidClassException)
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
			await _gradeSheetService.DeleteSingleClassGradeSheet(tenant!, classId, id);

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
		catch (InvalidClassException)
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
			await _gradeSheetService.SetSingleClassGradeSheetVisibility(tenant!, classId, id, request.IsVisible);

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
		catch (InvalidClassException)
		{
			return NotFound();
		}

	}
}
