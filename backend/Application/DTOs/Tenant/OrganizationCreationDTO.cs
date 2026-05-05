using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Tenant;

public class OrganizationCreationDTO
{
	[Required]
	[JsonPropertyName("name")]
	public string Name { get; set; } = string.Empty;

	[Required]
	[JsonPropertyName("plan")]
	public string Plan { get; set; } = string.Empty;

	[Required]
	[JsonPropertyName("card")]
	public PaymentCardDTO Card { get; set; } = null!;
}
