using Application.DTOs.Announcements;
using Application.DTOs.Tenant;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using System.Text.Json;
using System.Text.Json.Serialization;
using Api.Filters;

namespace Api.Controllers;

[Route("classes/{classId}/announcements")]
[ApiController]
[ServiceFilter(typeof(TenantFilter))]
public class AnnouncementController(AnnouncementService announcementService) : ControllerBase
{
	public readonly AnnouncementService _announcementService = announcementService;

	[HttpPut] 
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")] 
	public async Task<IActionResult> CreateSingleClassAnnouncement([FromRoute] string classId, [FromBody] CreateAnnouncementDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var id = await _announcementService.CreateSingleClassAnnouncement(tenant!, classId, request.Content, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, User.FindFirst("name")?.Value!);

		return StatusCode(StatusCodes.Status201Created, new {
			id
		});
	}

	[HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetSingleClassAnnouncements([FromRoute] string classId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
		var userType = Enum.Parse<Domain.Enums.UserType>(User.FindFirst("type")?.Value!);

		var announcements = await _announcementService.GetSingleClassAnnouncements(tenant!, classId, userType, userId);

		return Ok(announcements);
	}

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> DeleteAnnouncement([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;

		try
		{
			await _announcementService.DeleteSingleClassAnnouncement(tenant!, classId, id, userId);

			return NoContent();
		}
		catch(AnnouncementNotFoundException)
		{
			return NotFound();
		}
		catch(InvalidClassException)
		{
			return NotFound();
		}
	}
}
