using Domain.Enums;

namespace Domain.Entities;

public class Meeting
{
	public int Id { get; set; }
	public string Name { get; set; } = string.Empty;
	public string RoomId { get; set; } = string.Empty;

	public DateTime Time { get; set; } = DateTime.UtcNow;
	public MeetingStatus Status { get; set; } = MeetingStatus.ACTIVE;

	public string ClassId { get; set; } = string.Empty;
	public Class Class { get; set; } = null!;

	public Meeting() {}

	public Meeting(string name, string roomId, DateTime time, MeetingStatus status, string classId)
	{
		Name = name;
		RoomId = roomId;
		Time = time;
		Status = status;
		ClassId = classId;
	}
}
