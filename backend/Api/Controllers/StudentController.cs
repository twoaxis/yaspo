using Api.Filters;
using Application.DTOs.Class;
using Application.DTOs.Student;
using Application.DTOs.Tenant;
using Application.DTOs.User;
using Application.Services;
using Domain.Enums;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace Api.Controllers;

[Route("students")]
[ApiController]
[ServiceFilter(typeof(TenantFilter))]
public class StudentController(StudentService studentService) : ControllerBase
{
    private readonly StudentService _studentService = studentService;

	[HttpGet]
	[Authorize(Policy = "RequireStaff")]
	public async Task<IActionResult> GetStudents()
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var students = await _studentService.GetStudents(tenant!.Id);

		return Ok(students);
	}
	[HttpGet("{id}")]
	[Authorize(Policy = "RequireStaff")]
	public async Task<IActionResult> GetStudent([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var students = await _studentService.GetStudent(tenant!.Id, id);

			return Ok(students);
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
			return Forbid();
		}
	}
	[HttpPut]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageStudents")]
	public async Task<IActionResult> AddStudent([FromBody] AddStudentRequestDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var studentId = await _studentService.AddStudent(tenant!.Name, tenant!.Id, tenant!.Type, request.Name, request.Email, request.AutogeneratePassword, request.Password, request.SendInstructions);

			return Ok(new
			{
				student_id = studentId,
			});
		}
		catch (UserExistsException)
		{
			return Conflict();
		}
		catch (InvalidCredentialsException)
		{
			return BadRequest();
		}
	}

	[HttpPost("bulk")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageStudents")]
	public async Task<IActionResult> AddStudents([FromBody] List<AddStudentRequestDTO> request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var studentIds = await _studentService.AddStudents(tenant!.Name, tenant!.Id, tenant!.Type, request);

			return Ok(new
			{
				student_ids = studentIds,
			});
		}
		catch (UserExistsException)
		{
			return Conflict();
		}
		catch (InvalidCredentialsException)
		{
			return BadRequest();
		}
	}

	[HttpPost("{id}/classes")]
	[Authorize(Policy = "RequireManageStudents")]
	public async Task<IActionResult> AssignClasses([FromRoute] string id, [FromBody] AssignClassesDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _studentService.AssignClasses(tenant!.Id, id, request.ClassIds);
			return Ok();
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
			return Forbid();
		}
		catch (InvalidClassException)
		{
			return BadRequest();
		}
	}

	[HttpPatch("{id}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageStudents")]
	public async Task<IActionResult> UpdateStudentInfo([FromRoute] string id, [FromBody] UpdateStudentRequestDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _studentService.UpdateInfo(tenant!.Id, id, request.Name, request.Email);

			return Ok();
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
			return Forbid();
		}
		catch (UserExistsException)
		{
			return Conflict();
		}
	}
	[HttpPost("{id}/password")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageStudents")]
	public async Task<IActionResult> ResetStudentPassword([FromRoute] string id, [FromBody] ResetStudentPasswordRequestDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _studentService.ResetPassword(tenant!.Id, id, request.AutogeneratePassword, request.Password, request.SendInstructions);

			return Ok();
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
			return Forbid();
		}
		catch (InvalidCredentialsException)
		{
			return BadRequest();
		}
	}
	[HttpDelete("{id}")]
    [Authorize(Policy = "RequireStaff")]
    [Authorize(Policy = "RequireManageStudents")]
    public async Task<IActionResult> DeleteStudent([FromRoute] string id)
    {
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _studentService.DeleteStudent(tenant!.Id, id);

			return Ok();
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
			return Forbid();
		}
	}

	[HttpGet("{id}/classes")]
	[Authorize(Policy = "RequireManageStudents")]
	public async Task<IActionResult> GetStudentClasses([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			var classes = await _studentService.GetStudentClasses(tenant!.Id, id);

			if (tenant.Type == TenantType.SINGLE_CLASS)
			{
				return Ok(classes.FirstOrDefault()?.Id ?? string.Empty);
			}

			return Ok(classes);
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
			return Forbid();
		}
	}
}
