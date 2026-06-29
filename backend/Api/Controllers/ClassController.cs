using Application.DTOs.Class;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Api.Controllers;

[Route("classes")]
[ApiController]
public class ClassController(ClassService classService) : ControllerBase
{
	private readonly ClassService _classService = classService;

	[HttpGet]
	[Authorize(Policy = "RequireViewAllClasses")]
	public async Task<IActionResult> GetClasses()
	{
		var classes = await _classService.GetClasses();
		return Ok(classes);
	}

	[HttpGet("{id}")]
	[Authorize(Policy = "RequireViewAllClasses")]
	public async Task<IActionResult> GetClassById([FromRoute] string id)
	{
		var c = await _classService.GetClassById(id);
		return Ok(c);
	}

	[HttpPost]
	[Authorize(Policy = "RequireManageClasses")]
	public async Task<IActionResult> CreateClass([FromBody] CreateClassDTO request)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var id = await _classService.CreateClass(request.Name);
		return Ok(new { id });
	}

	[HttpPut("{id}")]
	[Authorize(Policy = "RequireManageClasses")]
	public async Task<IActionResult> UpdateClass([FromRoute] string id, [FromBody] UpdateClassDTO request)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		await _classService.UpdateClass(id, request.Name);
		return Ok();
	}

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireManageClasses")]
	public async Task<IActionResult> DeleteClass([FromRoute] string id)
	{
		await _classService.DeleteClass(id);
		return Ok();
	}
}
