using Domain.Interfaces;
using Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Domain.Enums;

namespace Data.Repositories;

public class MeetingRepository(AppDbContext appDbContext): IMeetingRepository
{
	private readonly AppDbContext _context = appDbContext;

	public async Task<List<Meeting>> GetMeetingsForClass(string classId)
	{
		return await _context.Meetings
			.Where(m => m.ClassId == classId)
			.OrderByDescending(m => m.Time)
			.ToListAsync();
	}

	public async Task<Meeting> CreateMeeting(string name, string classId, DateTime time, MeetingStatus meetingStatus)
	{
		var roomId = Guid.NewGuid().ToString();
		var meeting = new Meeting
		{
			Name = name,
			RoomId = roomId,
			ClassId = classId,
			Time = time,
			Status = meetingStatus
		};
		_context.Meetings.Add(meeting);
		await _context.SaveChangesAsync();
		return meeting;
	}

	public async Task<List<Meeting>> GetActiveMeetingsForClass(string classId)
	{
		return await _context.Meetings
			.Where(m => m.ClassId == classId && m.Status == MeetingStatus.ACTIVE)
			.ToListAsync();
	}

	public async Task<Meeting?> GetMeetingById(int id)
	{
		return await _context.Meetings.FirstOrDefaultAsync(m => m.Id == id);
	}

	public async Task UpdateMeeting(Meeting meeting)
	{
		_context.Meetings.Update(meeting);
		await _context.SaveChangesAsync();
	}

	public async Task<List<MeetingChatMessage>> GetChatMessages(int meetingId)
	{
		return await _context.MeetingChatMessages
			.Where(c => c.MeetingId == meetingId)
			.OrderBy(c => c.SentAt)
			.ToListAsync();
	}

	public async Task<MeetingChatMessage> AddChatMessage(int meetingId, string senderId, string senderName, string message)
	{
		var chatMessage = new MeetingChatMessage(meetingId, senderId, senderName, message);
		_context.MeetingChatMessages.Add(chatMessage);
		await _context.SaveChangesAsync();
		return chatMessage;
	}

	public async Task SaveChangesAsync()
	{
		await _context.SaveChangesAsync();
	}
}
