using Application.DTOs.Auth;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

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
            var response = await _authService.Signup(request.Name, request.Email, request.Password, request.FcmToken);
            return Ok(response);
        }
        catch (UserExistsException)
        {
            return Conflict();
        }

    }

    [HttpPost("signup/verify")]
    public async Task<IActionResult> VerifySignup([FromBody] SignupVerifyDTO request)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }

        try
        {
            var response = await _authService.VerifySignup(request.Email, request.Otp, request.FcmToken);
            return Ok(response);
        }
        catch (UserNotFoundException)
        {
            return Unauthorized();
        }
        catch (InvalidTokenException)
        {
            return Unauthorized();
        }
        catch (InvalidCredentialsException)
        {
            return Unauthorized();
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
		catch (EmailNotVerifiedException)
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
	[HttpPost("logout")]
	[Authorize]
	public async Task<IActionResult> Logout([FromBody] LogoutDTO request)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _authService.Logout(User.FindFirst(ClaimTypes.NameIdentifier)?.Value!, request.RefreshToken, request.FcmToken);
			return Ok();
		}
		catch (InvalidRefreshTokenException)
		{
			return Unauthorized();
		}
	}
	[HttpPost("reset-password")]
	public async Task<IActionResult> ResetPassword([FromBody] ResetPasswordRequestDTO request)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		await _authService.RequestPasswordReset(request.Email);
		return Ok();
	}

	[HttpPost("reset-password/verify")]
	public async Task<IActionResult> Verify([FromBody] ResetPasswordVerifyDTO request)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _authService.VerifyPasswordReset(request.Email, request.Otp);
			return Ok();
		}
		catch (InvalidTokenException)
		{
			return Unauthorized();
		}
		catch (UserNotFoundException)
		{
			return Unauthorized();
		}
		catch (InvalidCredentialsException)
		{
			return Unauthorized();
		}
	}

	[HttpPost("reset-password/submit")]
	public async Task<IActionResult> SubmitPasswordReset([FromBody] ResetPasswordSubmitDTO request)
	{
		if (!ModelState.IsValid)
		{
			return BadRequest(ModelState);
		}

		try
		{
			await _authService.SubmitPasswordReset(request.Email, request.Otp, request.NewPassword);
			return Ok();
		}
		catch (InvalidTokenException)
		{
			return Unauthorized();
		}
		catch (UserNotFoundException)
		{
			return Unauthorized();
		}
		catch (InvalidCredentialsException)
		{
			return Unauthorized();
		}
	}


}