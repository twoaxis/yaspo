using Application.DTOs.Class;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Controllers;

[Route("classes")]
[ApiController]
[ServiceFilter(typeof(Filters.TenantFilter))]
public class ClassController(ClassService classService) : ControllerBase
{
	private readonly ClassService _classService = classService;

	[HttpGet]
	[Authorize(Policy = "RequireManageClasses")]
	public async Task<IActionResult> GetClasses()
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		var classes = await _classService.GetClasses(tenant!.Id);
		return Ok(classes);
	}

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireManageClasses")]
	public async Task<IActionResult> GetClassById([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			var c = await _classService.GetClassById(id, tenant!.Id);
			return Ok(c);
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}

	[HttpPost]
	[Authorize(Policy = "RequireManageClasses")]
	public async Task<IActionResult> CreateClass([FromBody] CreateClassDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var id = await _classService.CreateClass(tenant!.Id, request.Name);
			return Ok(new { id });
		}
		catch (InvalidTenantException)
		{
			return Forbid();
		}
	}

	[HttpPut("{id}")]
	[Authorize(Policy = "RequireManageClasses")]
	public async Task<IActionResult> UpdateClass([FromRoute] string id, [FromBody] UpdateClassDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _classService.UpdateClass(id, tenant!.Id, request.Name);
			return Ok();
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
		catch (InvalidTenantException)
		{
			return Forbid();
		}
	}

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireManageClasses")]
	public async Task<IActionResult> DeleteClass([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _classService.DeleteClass(id, tenant!.Id);
			return Ok();
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
		catch (InvalidTenantException)
		{
			return Forbid();
		}
	}

	[HttpPut("{classId}/students/{studentId}")]
	[Authorize(Policy = "RequireManageStudents")]
	public async Task<IActionResult> AssignStudentToClass([FromRoute] string classId, [FromRoute] string studentId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _classService.AssignStudentToClass(tenant!.Id, classId, studentId);
			return Ok();
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidTenantException)
		{
			return Forbid();
		}
		catch (InvalidUserTypeException)
		{
			return BadRequest();
		}
	}

	[HttpDelete("{classId}/students/{studentId}")]
	[Authorize(Policy = "RequireManageStudents")]
	public async Task<IActionResult> RemoveStudentFromClass([FromRoute] string classId, [FromRoute] string studentId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _classService.RemoveStudentFromClass(tenant!.Id, classId, studentId);
			return Ok();
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidTenantException)
		{
			return Forbid();
		}
		catch (InvalidUserTypeException)
		{
			return BadRequest();
		}
	}

	[HttpPut("{classId}/staff/{staffId}")]
	[Authorize(Policy = "RequireManageStaff")]
	public async Task<IActionResult> AssignStaffToClass([FromRoute] string classId, [FromRoute] string staffId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _classService.AssignStaffToClass(tenant!.Id, classId, staffId);
			return Ok();
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidTenantException)
		{
			return Forbid();
		}
		catch (InvalidUserTypeException)
		{
			return BadRequest();
		}
		catch (InvalidPermissionException)
		{
			return BadRequest();
		}
	}

	[HttpDelete("{classId}/staff/{staffId}")]
	[Authorize(Policy = "RequireManageStaff")]
	public async Task<IActionResult> RemoveStaffFromClass([FromRoute] string classId, [FromRoute] string staffId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _classService.RemoveStaffFromClass(tenant!.Id, classId, staffId);
			return Ok();
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidTenantException)
		{
			return Forbid();
		}
		catch (InvalidUserTypeException)
		{
			return BadRequest();
		}
		catch (InvalidPermissionException)
		{
			return BadRequest();
		}
	}
}
