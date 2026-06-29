using Application.DTOs.Announcements;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Api.Controllers;

[Route("classes/{classId}/announcements")]
[ApiController]
public class AnnouncementController(AnnouncementService announcementService) : ControllerBase
{
	public readonly AnnouncementService _announcementService = announcementService;

	[HttpPut] 
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")] 
	public async Task<IActionResult> CreateAnnouncement([FromRoute] string classId, [FromBody] CreateAnnouncementDTO request)
	{if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		var id = await _announcementService.CreateAnnouncement(classId, request.Content, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, User.FindFirst("name")?.Value!);

		return StatusCode(StatusCodes.Status201Created, new {
			id
		});
	}

	[HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetAnnouncements([FromRoute] string classId)
	{var announcements = await _announcementService.GetAnnouncements(classId, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

		return Ok(announcements);
	}
		
	[HttpDelete("{id}")]
	[Authorize(Policy = "RequireStaff")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> DeleteAnnouncement([FromRoute] string classId, [FromRoute] string id)
	{try
		{
			await _announcementService.DeleteAnnouncement(classId, id, User.FindFirst(ClaimTypes.NameIdentifier)?.Value!);

			return NoContent();
		}
		catch(AnnouncementNotFoundException)
		{
			return NotFound();
		}
	}
}
