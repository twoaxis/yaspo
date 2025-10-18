using Application.DTOs.Auth;
using Application.Services;
using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;
using Microsoft.AspNetCore.Mvc;

namespace Api.Controllers;

[Route("auth")]
[ApiController]
public class AuthController(AuthService authService ,VerificationService verificationService) : ControllerBase
{
    public readonly AuthService _authService = authService;
	public readonly VerificationService _verificationService = verificationService;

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
			var token = await _verificationService.GenerateVerificationToken(request.Email);
			await _verificationService.SendVerificationEmail(request.Email, token);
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
			var response = await _authService.Login(request.Email, request.Password);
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

    [HttpGet("verify")]
    public async Task<IActionResult> VerifyEmail([FromQuery] string token)
    {
        try
        {
            var result = await _verificationService.VerifyEmail(token);
            if (result)
            {
                return Ok(new { message = "Email verified successfully." });
            }
            else
            {
                return BadRequest(new { message = "Email verification failed." });
            }
        }
        catch (Exception ex)
        {
            return BadRequest(new { message = ex.Message });
        }
    }
}