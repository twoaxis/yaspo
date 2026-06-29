using Application.DTOs.User;
using Application.Services;
using Domain.Enums;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Api.Controllers;

[Route("users")]
[ApiController]
public class UserController(UserService userService) : ControllerBase
{
    public readonly UserService _userService = userService;

    [HttpGet("{id}")]
    [Authorize]
    public async Task<ActionResult> GetUserProfile([FromRoute] string id)
    {
        try
        {
            var user = await _userService.GetUserProfile(id);
            return Ok(user);
        }
        catch (UserNotFoundException)
        {
            return NotFound();
        }

    }


	[HttpPost("me")]
	[Authorize(Policy = "RequireManageSelfProfile")]
	public async Task<ActionResult> SetSelfProfile([FromBody] UpdateProfileRequestDTO request)
	{
		try
		{
			await _userService.UpdateName(User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, request.Name);
			return Ok();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
	}

	[HttpGet("me/classes")]
	[Authorize]
	public async Task<ActionResult> GetMyClasses()
	{
		var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

		if (string.IsNullOrEmpty(userId))
		{
			return Unauthorized();
		}

		try
		{
			var classes = await _userService.GetUserClasses(userId);
			return Ok(classes);
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
	}
}
