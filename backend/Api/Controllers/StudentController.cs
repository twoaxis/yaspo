using Application.DTOs.Student;
using Application.DTOs.Tenant;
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

public class StudentController(StudentService studentService) : ControllerBase
{
    private readonly StudentService _studentService = studentService;

	[HttpGet]
	[Authorize(Policy = "RequireStaff")]
	public async Task<IActionResult> GetStudents()
	{
		var tenantClaim = User.FindFirst("tenant")?.Value;
		if (string.IsNullOrEmpty(tenantClaim) && tenantClaim!.Trim() == "{}") return Forbid();
		var tenant = JsonSerializer.Deserialize<TokenTenantDTO>(tenantClaim, new JsonSerializerOptions { PropertyNameCaseInsensitive = true, Converters = { new JsonStringEnumConverter() } });

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var students = await _studentService.GetStudents(tenant!.Id);

			return Ok(students);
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
	[HttpPut]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageStudents")]
	public async Task<IActionResult> AddStudent([FromBody] AddStudentRequestDTO request)
	{
		var tenantClaim = User.FindFirst("tenant")?.Value;
		if (string.IsNullOrEmpty(tenantClaim) && tenantClaim!.Trim() == "{}") return Forbid();
		var tenant = JsonSerializer.Deserialize<TokenTenantDTO>(tenantClaim, new JsonSerializerOptions { PropertyNameCaseInsensitive = true, Converters = { new JsonStringEnumConverter() } });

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
	[HttpDelete("{id}")]
    [Authorize(Policy = "RequireStaff")]
    [Authorize(Policy = "RequireManageStudents")]
    public async Task<IActionResult> DeleteStudent([FromRoute] string id)
    {
		var tenantClaim = User.FindFirst("tenant")?.Value;
		if (string.IsNullOrEmpty(tenantClaim) && tenantClaim!.Trim() == "{}") return Forbid();

		var tenant = JsonSerializer.Deserialize<TokenTenantDTO>(tenantClaim, new JsonSerializerOptions { PropertyNameCaseInsensitive = true, Converters = { new JsonStringEnumConverter() } });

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
			return NotFound();
		}
		catch (InvalidUserTypeException)
		{
			return Forbid();
		}
	}

}
