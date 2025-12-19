using Application.DTOs.Auth;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Mvc;

namespace Api.Controllers;

[Route("auth")]
[ApiController]
public class AuthController(AuthService authService) : ControllerBase
{
    public readonly AuthService _authService = authService;

    [HttpPost("signup")]
    public async Task<IActionResult> Signup([FromBody] SignupRequestDTO request)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }

        try
        {
            var response = await _authService.Signup(request.Name, request.Email, request.Password);
            return Ok(response);
        }
        catch (UserExistsException)
        {
            return Conflict();
        }

    }

	[HttpPost("login")]
	public async Task<IActionResult> Login([FromBody] LoginRequestDTO request)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var response = await _authService.Login(request.Email, request.Password, request.FcmToken);
			return Ok(response);
		}
		catch (InvalidCredentialsException)
		{
			return Unauthorized();
		}

	}
	[HttpPost("refresh")]
	public async Task<IActionResult> Refresh([FromBody] RefreshDTO request)
    {
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			var response = await _authService.Refresh(request.RefreshToken);
			return Ok(response);
		}
		catch (InvalidRefreshTokenException)
		{
			return Unauthorized();
		}
	}
}