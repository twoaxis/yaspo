using System.ComponentModel.DataAnnotations;

namespace Application.DTOs.Tenant;

public class TenantUpdateDTO
{
	[Required]
	public string Name { get; set; } = string.Empty;
}
