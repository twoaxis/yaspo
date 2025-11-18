using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Application.DTOs.Staff
{
    public class AddStaffRequestDTO
    {
        public string Name { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public bool AutogeneratePassword { get; set; }
        public string Password { get; set; } = string.Empty;
        public bool SendInstructions { get; set; }
    }
}
