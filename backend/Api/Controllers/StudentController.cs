using Application.DTOs.Class;
using Application.DTOs.Student;
using Application.Services;
using Domain.Enums;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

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
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var students = await _studentService.GetStudents();

		return Ok(students);
	}
	[HttpGet("{id}")]
	[Authorize(Policy = "RequireStaff")]
	public async Task<IActionResult> GetStudent([FromRoute] string id)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var students = await _studentService.GetStudent(id);

			return Ok(students);
		}
		catch (UserNotFoundException)
		{
			return NotFound();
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
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var studentId = await _studentService.AddStudent(request.Name, request.Email, request.AutogeneratePassword, request.Password, request.SendInstructions);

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
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var studentIds = await _studentService.AddStudents(request);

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
		try
		{
			await _studentService.AssignClasses(id, request.ClassIds);
			return Ok();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidUserTypeException)
		{
			return Forbid();
		}
	}

	[HttpPatch("{id}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireManageStudents")]
	public async Task<IActionResult> UpdateStudentInfo([FromRoute] string id, [FromBody] UpdateStudentRequestDTO request)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _studentService.UpdateInfo(id, request.Name, request.Email);

			return Ok();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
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
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _studentService.ResetPassword(id, request.AutogeneratePassword, request.Password, request.SendInstructions);

			return Ok();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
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
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _studentService.DeleteStudent(id);

			return Ok();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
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
		try
		{
			var classes = await _studentService.GetStudentClasses(id);

			return Ok(classes);
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
		catch (InvalidUserTypeException)
		{
			return Forbid();
		}
	}
}
