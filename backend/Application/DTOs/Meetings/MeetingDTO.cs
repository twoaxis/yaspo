namespace Application.DTOs.Meetings;

public class MeetingDTO
{
	public int Id { get; set; }
	public string Name { get; set; } = string.Empty;
	public DateTime Time { get; set; }
	public string Status { get; set; } = string.Empty;
}
