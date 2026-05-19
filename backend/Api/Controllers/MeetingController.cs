using Api.Filters;
using Application.DTOs.Meetings;
using Application.DTOs.Tenant;
using Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Api.Controllers;

[Route("classes/{classId}/meetings")]
[ApiController]
[ServiceFilter(typeof(TenantFilter))]
public class MeetingController(MeetingService meetingService) : ControllerBase
{
	private readonly MeetingService _meetingService = meetingService;

	[HttpGet]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetMeetings([FromRoute] string classId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;

		var meetings = await _meetingService.GetMeetings(tenant!, classId, userId);

		return Ok(meetings);
	}

	[HttpPost]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> StartMeeting([FromRoute] string classId, [FromBody] CreateMeetingDTO dto)
	{
		if (!ModelState.IsValid)
			return BadRequest(ModelState);

		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
		var userName = User.FindFirst("name")?.Value ?? userId;

		var (meeting, token) = await _meetingService.StartMeeting(tenant!, dto.Name, classId, userId, userName);

		return StatusCode(StatusCodes.Status201Created, new
		{
			meeting,
			token
		});
	}

	[HttpPost("{meetingId:int}/join")]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> JoinMeeting([FromRoute] string classId, [FromRoute] int meetingId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
		var userName = User.FindFirst("name")?.Value ?? userId;

		var token = await _meetingService.JoinMeeting(tenant!, meetingId, classId, userId, userName);

		return Ok(new { token });
	}

	[HttpPost("{meetingId:int}/end")]
	[Authorize(Policy = "RequireEducator")]
	public async Task<IActionResult> EndMeeting([FromRoute] string classId, [FromRoute] int meetingId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;

		await _meetingService.EndMeeting(tenant!, meetingId, classId, userId);

		return NoContent();
	}

	[HttpPost("{meetingId:int}/leave")]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> LeaveMeeting([FromRoute] string classId, [FromRoute] int meetingId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;

		await _meetingService.LeaveMeeting(tenant!, meetingId, classId, userId);

		return NoContent();
	}

	[HttpGet("{meetingId:int}/chat")]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> GetChatMessages([FromRoute] string classId, [FromRoute] int meetingId)
	{
		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;

		var messages = await _meetingService.GetChatMessages(tenant!, meetingId, classId, userId);

		return Ok(messages);
	}

	[HttpPost("{meetingId:int}/chat")]
	[Authorize(Policy = "RequireStudentOrEducator")]
	public async Task<IActionResult> SendChatMessage(
		[FromRoute] string classId, [FromRoute] int meetingId, [FromBody] SendChatMessageDTO dto)
	{
		if (!ModelState.IsValid)
			return BadRequest(ModelState);

		var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value!;
		var userName = User.FindFirst("name")?.Value ?? userId;

		var message = await _meetingService.SendChatMessage(tenant!, meetingId, classId, userId, userName, dto.Message);

		return StatusCode(StatusCodes.Status201Created, message);
	}
}
