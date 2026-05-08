using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Tenant;

public class ChangePlanDTO
{
    [Required]
    [JsonPropertyName("plan")]
    public string Plan { get; set; } = string.Empty;
}
