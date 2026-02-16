using System.ComponentModel.DataAnnotations;

namespace Application.DTOs.Staff;

public class UpdateStaffInfoRequestDTO
{
    public string? Name { get; set; }
    public string? Email { get; set; }
    public ICollection<string>? Permissions { get; set; }
}
