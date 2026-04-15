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
[ServiceFilter(typeof(ClassMembershipFilter))]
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

		try
		{
			var id = await _announcementService.CreateSingleClassAnnouncement(tenant!, classId, request.Content, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, User.FindFirst("name")?.Value!);

			return StatusCode(StatusCodes.Status201Created, new {
				id
			});
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}

	[HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetSingleClassAnnouncements([FromRoute] string classId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			var announcements = await _announcementService.GetSingleClassAnnouncements(tenant!, classId);

			return Ok(announcements);
		}
		catch (InvalidClassException)
		{
			return NotFound();
		}
	}

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> DeleteAnnouncement([FromRoute] string classId, [FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _announcementService.DeleteSingleClassAnnouncement(tenant!, classId, id);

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
