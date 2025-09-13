using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Application.DTOs.Student
{
    public class AddStudentRequestDTO
    {
        [Required]
        public string Name { get; set; } = string.Empty;
        [Required]
        [EmailAddress]
        public string Email { get; set; } = string.Empty;
        public bool AutogeneratePassword { get; set; } = false;
        public string Password { get; set; } = string.Empty;
        public bool SendInstructions { get; set; } = true;

    }
}
