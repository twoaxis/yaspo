using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Application.DTOs.Staff;

public class AddStaffRequestDTO
{
    [Required]
    [JsonPropertyName("name")]
    public string Name { get; set; } = string.Empty;
    [Required]
    [JsonPropertyName("title")]
    public string Title { get; set; } = string.Empty;
    [Required]
    [JsonPropertyName("email")]
    [EmailAddress]
    public string Email { get; set; } = string.Empty;
    [JsonPropertyName("autogenerate_password")]
    public bool AutogeneratePassword { get; set; } = false;
    [JsonPropertyName("password")]
    public string Password { get; set; } = string.Empty;
    [JsonPropertyName("send_instructions")]
    public bool SendInstructions { get; set; } = false;
}
