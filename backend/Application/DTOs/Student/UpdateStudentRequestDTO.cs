using System.ComponentModel.DataAnnotations;

namespace Application.DTOs.Student;

public class UpdateStudentRequestDTO
{
    [Required]
    public string Name { get; set; } = string.Empty;
    [Required]
    [EmailAddress]
    public string Email { get; set; } = string.Empty;

}
