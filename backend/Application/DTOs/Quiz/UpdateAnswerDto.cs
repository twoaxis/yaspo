using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Application.DTOs.Quiz;
public class UpdateAnswerDto
{
    [Required]
    [JsonPropertyName("text")]
    public string Text { get; set; } = null!;
}
