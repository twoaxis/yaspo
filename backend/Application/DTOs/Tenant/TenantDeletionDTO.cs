using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Tenant;

public class TenantDeletionDTO
{
	[JsonPropertyName("password")]
	[MinLength(6)]
	public string Password { get; set; } = string.Empty;
}
