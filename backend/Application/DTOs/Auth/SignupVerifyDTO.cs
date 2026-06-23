using System.ComponentModel.DataAnnotations;

namespace Application.DTOs.Auth;

public class SignupVerifyDTO
{
    [Required]
    [EmailAddress]
    public string Email { get; set; } = null!;

    [Required]
    [MinLength(6)]
    public string Otp { get; set; } = null!;

    public string? FcmToken { get; set; }
}
