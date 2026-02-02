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

[Route("announcements")]
[ApiController]
[ServiceFilter(typeof(TenantFilter))]
public class AnnouncementController(AnnouncementService announcementService) : ControllerBase
{
	public readonly AnnouncementService _announcementService = announcementService;

	[HttpPut] 
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")] 
	public async Task<IActionResult> CreateSingleClassAnnouncement([FromBody] CreateAnnouncementDTO request)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var id = await _announcementService.CreateSingleClassAnnouncement(tenant!.Id, request.Content, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, User.FindFirst("name")?.Value!);

		return StatusCode(StatusCodes.Status201Created, new {
			id
		});
	}

	[HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetSingleClassAnnouncements()
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		var announcements = await _announcementService.GetSingleClassAnnouncements(tenant!.Id);

		return Ok(announcements);
	}

	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> DeleteAnnouncement([FromRoute] string id)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

		try
		{
			await _announcementService.DeleteSingleClassAnnouncement(tenant!.Id, id);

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
