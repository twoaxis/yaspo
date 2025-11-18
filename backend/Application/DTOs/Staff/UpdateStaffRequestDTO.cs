using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Application.DTOs.Staff
{
    public class UpdateStaffRequestDTO
    {
        public string Name { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public bool RegeneratePassword { get; set; }
        public string Password { get; set; } = string.Empty;
    }
}
