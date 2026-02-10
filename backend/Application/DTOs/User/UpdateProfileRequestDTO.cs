using Domain.Enums;
using System.Text.Json.Serialization;

namespace Application.DTOs.User;

public class UpdateProfileRequestDTO
{
    [JsonPropertyName("name")]
    public string Name { get; set; } = string.Empty;
}
