using Domain.Enums;
using System.Text.Json.Serialization;

namespace Application.DTOs.Tenant;

public class TokenTenantDTO
{
	[JsonPropertyName("id")]
	public string Id { get; set; } = string.Empty;

	[JsonPropertyName("name")]
	public string Name { get; set; } = string.Empty;

	[JsonPropertyName("type")]
	public TenantType Type { get; set; }

	[JsonPropertyName("plan")]
	public string? Plan { get; set; }

}
