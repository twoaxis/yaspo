using System.ComponentModel.DataAnnotations;

namespace Application.DTOs.Meetings;

public class CreateMeetingDTO
{
	[Required]
	public string Name { get; set; } = string.Empty;
}
