
using Domain.Entities;
using Domain.Enums;

namespace Domain.Interfaces;

public interface IMeetingRepository
{
	public Task<List<Meeting>> GetMeetingsForClass(string classId);
	public Task<List<Meeting>> GetActiveMeetingsForClass(string classId);

	public Task<Meeting?> GetMeetingById(int id);
	public Task<Meeting> CreateMeeting(string name, string classId, DateTime time, MeetingStatus meetingStatus);
	public Task UpdateMeeting(Meeting meeting);
	public Task<List<MeetingChatMessage>> GetChatMessages(int meetingId);
	public Task<MeetingChatMessage> AddChatMessage(int meetingId, string senderId, string senderName, string message);
	public Task SaveChangesAsync();
}
