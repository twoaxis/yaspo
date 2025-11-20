using Domain.Enums;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Application.DTOs.Staff
{
    public class PermissionDTO
    {
        [JsonPropertyName("userId")]
        public string userId { get; set; } = string.Empty;

        [JsonPropertyName("type")]
        public PermissionType Type { get; set; }
    }
}
