using Domain.Entities;
using Domain.Enums;
using System;
using System.Collections.Generic;
using System.Text.Json.Serialization;

namespace Application.DTOs.Staff;

public class UpdateStaffRequestDTO
{
    [JsonPropertyName("name")]
    public string Name { get; set; } = string.Empty;
    [JsonPropertyName("title")]
    public string Title { get; set; } = string.Empty;
    [JsonPropertyName("email")]
    public string Email { get; set; } = string.Empty;
    [JsonPropertyName("autogenerate_password")]
    public bool RegeneratePassword { get; set; } = false;
    [JsonPropertyName("password")]
    public string Password { get; set; } = string.Empty;
    [JsonPropertyName("permissions")]
    public List<string> Permissions { get; set; } = [];
}
