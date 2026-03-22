using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Class;

public class UpdateClassDTO
{
	[Required]
	[JsonPropertyName("name")]
	public string Name { get; set; } = string.Empty;
}
