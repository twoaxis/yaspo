using System.ComponentModel.DataAnnotations;

namespace Application.DTOs.Staff;

public class ResetStaffPasswordRequestDTO
{
    [Required]
    public bool AutogeneratePassword { get; set; }
    public string? Password { get; set; }
    [Required]
    public bool SendInstructions { get; set; }
}
