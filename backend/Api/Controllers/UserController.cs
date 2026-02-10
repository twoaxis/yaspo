using Api.Filters;
using Application.DTOs.Tenant;
using Application.DTOs.User;
using Application.Tests.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace Api.Controllers;

[Route("users")]
[ApiController]
[ServiceFilter(typeof(TenantFilter))]
public class UserController(UserService userService) : ControllerBase
{
    public readonly UserService _userService = userService;

    [HttpGet("{id}")]
    public async Task<ActionResult> GetUserProfile([FromRoute] string id)
    {
        var tenant = HttpContext.Items["Tenant"] as TokenTenantDTO;

        try
        {
            var user = await _userService.GetUserProfile(tenant!.Id, id);

            return Ok(user);
        }
        catch(InvalidTenantException)
        {
            return NotFound();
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
		catch (InvalidTenantException)
		{
			return NotFound();
		}
		catch (UserNotFoundException)
		{
			return NotFound();
		}
	}
}
