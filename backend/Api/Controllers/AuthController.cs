using Application.DTOs;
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
        if(!ModelState.IsValid)
        {
            return BadRequest(ModelState);
        }
        
        try
        {
            var token = await _authService.Signup(request.Name, request.Email, request.Password);
            return Ok(new AuthResponseDTO
            {
                AccessToken = token,
                RefreshToken = "test"
            });
        }
        catch(UserExistsException)
        {
            return Conflict();
        }



    }
}