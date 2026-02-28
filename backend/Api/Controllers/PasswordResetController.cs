using Application.DTOs.Auth;
using Application.Services;
using Domain.Exceptions;
using Microsoft.AspNetCore.Mvc;

namespace Api.Controllers;

[ApiController]
[Route("reset-password")]
public class PasswordResetController(PasswordResetService passwordResetService) : ControllerBase
{
    private readonly PasswordResetService _passwordResetService = passwordResetService;

    [HttpPost]
    public async Task<IActionResult> ResetPassword([FromBody] ResetPasswordRequestDTO request)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }

        await _passwordResetService.RequestPasswordReset(request.Email);
        return Ok();
    }

    [HttpPost("verify")]
    public async Task<IActionResult> Verify([FromBody] ResetPasswordVerifyDTO request)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }

        try
        {
            await _passwordResetService.VerifyPasswordReset(request.Email, request.Otp);
            return Ok();
        }
        catch (ResetPasswordVerifyException)
        {
            return NotFound();
        }
    }

    [HttpPost("submit")]
    public async Task<IActionResult> SubmitPasswordReset([FromBody] ResetPasswordSubmitDTO request)
    {
        if (!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }

        try
        {
            await _passwordResetService.SubmitPasswordReset(request.Email, request.Otp, request.NewPassword);
            return Ok();
        }
        catch (SubmitNewPasswordException)
        {
            return NotFound();
        }
    }
}


