
using System.ComponentModel.DataAnnotations;
using System.Text.Json.Serialization;

namespace Application.DTOs.Assignment
{
    public class CreateAssignmentDTO
    {
        [Required]
        [JsonPropertyName("title")]
        public string Title { get; set; } = string.Empty;
        [Required]
        [JsonPropertyName("description")]
        public string Description { get; set; } = string.Empty;
        [JsonPropertyName("max_grade")]
        public int MaxGrade { get; set; }
        [Required]
        [JsonPropertyName("due_date")]
        public DateTime DueDate { get; set; }
        [Required]
        [JsonPropertyName("class_id")]
        public string ClassId { get; set; } = string.Empty;

    }
}
