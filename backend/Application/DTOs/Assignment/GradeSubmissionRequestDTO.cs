using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Assignment;

public class GradeSubmissionRequestDTO
{
    [Required]
    [JsonPropertyName("grade")]
    public int Grade { get; set; }
}
