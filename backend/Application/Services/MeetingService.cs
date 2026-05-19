using Application.DTOs.Meetings;
using Application.DTOs.Tenant;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Domain.Entities;
using Livekit.Server.Sdk.Dotnet;
using Microsoft.Extensions.Configuration;

namespace Application.Services;

public class MeetingService(
	IClassRepository classRepository,
	IUserRepository userRepository,
	IMeetingRepository meetingRepository,
	IConfiguration configuration) : BaseClassService(classRepository, userRepository)
{
	private readonly IMeetingRepository _meetingRepository = meetingRepository;
	private readonly IConfiguration _configuration = configuration;

	private (string apiKey, string apiSecret) GetLiveKitConfig()
	{
		var apiKey = _configuration["LiveKit:ApiKey"] ?? "devkey";
		var apiSecret = _configuration["LiveKit:ApiSecret"] ?? "secret";
		return (apiKey, apiSecret);
	}

	private RoomServiceClient GetRoomServiceClient()
	{
		var (apiKey, apiSecret) = GetLiveKitConfig();
		var url = _configuration["LiveKit:Url"] ?? "http://192.168.1.8:7880";
		return new RoomServiceClient(url, apiKey, apiSecret);
	}

	private string GenerateToken(string roomId, string userId, string userName)
	{
		var (apiKey, apiSecret) = GetLiveKitConfig();
		var token = new AccessToken(apiKey, apiSecret);
		token.WithIdentity(userId);
		token.WithName(userName);
		token.WithGrants(new VideoGrants { RoomJoin = true, Room = roomId, CanPublish = true, CanSubscribe = true, CanPublishData = true });
		return token.ToJwt();
	}

	public async Task<List<MeetingDTO>> GetMeetings(TokenTenantDTO tenant, string classId, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var meetings = await _meetingRepository.GetMeetingsForClass(resolvedClassId);

		var activeMeetings = meetings.Where(m => m.Status == MeetingStatus.ACTIVE).ToList();
		if (activeMeetings.Count > 0)
		{
			try
			{
				var client = GetRoomServiceClient();
				foreach (var m in activeMeetings)
				{
					var listResponse = await client.ListParticipants(new ListParticipantsRequest { Room = m.RoomId });
					if (listResponse.Participants.Count == 0)
					{
						m.Status = MeetingStatus.COMPLETED;
						await _meetingRepository.UpdateMeeting(m);
					}
				}
			}
			catch (Exception ex)
			{
				Console.WriteLine($"Error auto-cleaning empty meetings: {ex.Message}");
			}
		}

		return meetings.Select(m => new MeetingDTO
		{
			Id = m.Id,
			Name = m.Name,
			Time = m.Time,
			Status = m.Status.ToString()
		}).ToList();
	}

	public async Task<(MeetingDTO meeting, string token)> StartMeeting(
		TokenTenantDTO tenant, string name, string classId, string userId, string userName)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var meeting = await _meetingRepository.CreateMeeting(name, resolvedClassId, DateTime.UtcNow, MeetingStatus.ACTIVE);

		var token = GenerateToken(meeting.RoomId, userId, userName);

		return (new MeetingDTO
		{
			Id = meeting.Id,
			Name = meeting.Name,
			Time = meeting.Time,
			Status = meeting.Status.ToString()
		}, token);
	}

	public async Task<string> JoinMeeting(
		TokenTenantDTO tenant, int meetingId, string classId, string userId, string userName)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var meeting = await _meetingRepository.GetMeetingById(meetingId)
			?? throw new Exception("Meeting not found");

		if (meeting.ClassId != resolvedClassId)
			throw new InvalidClassException();

		if (meeting.Status != MeetingStatus.ACTIVE)
			throw new Exception("Meeting is not active");

		return GenerateToken(meeting.RoomId, userId, userName);
	}

	public async Task EndMeeting(TokenTenantDTO tenant, int meetingId, string classId, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var meeting = await _meetingRepository.GetMeetingById(meetingId)
			?? throw new Exception("Meeting not found");

		if (meeting.ClassId != resolvedClassId)
			throw new InvalidClassException();

		meeting.Status = MeetingStatus.COMPLETED;
		await _meetingRepository.UpdateMeeting(meeting);

		try
		{
			var client = GetRoomServiceClient();
			await client.DeleteRoom(new DeleteRoomRequest { Room = meeting.RoomId });
		}
		catch (Exception ex)
		{
			Console.WriteLine($"Error deleting LiveKit room: {ex.Message}");
		}
	}

	public async Task LeaveMeeting(TokenTenantDTO tenant, int meetingId, string classId, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var meeting = await _meetingRepository.GetMeetingById(meetingId)
			?? throw new Exception("Meeting not found");

		if (meeting.ClassId != resolvedClassId)
			throw new InvalidClassException();

		try
		{
			var client = GetRoomServiceClient();
			var listResponse = await client.ListParticipants(new ListParticipantsRequest { Room = meeting.RoomId });
			var remainingParticipants = listResponse.Participants;

			var activeOthersCount = remainingParticipants.Count(p => p.Identity != userId);
			if (activeOthersCount == 0)
			{
				meeting.Status = MeetingStatus.COMPLETED;
				await _meetingRepository.UpdateMeeting(meeting);

				try
				{
					await client.DeleteRoom(new DeleteRoomRequest { Room = meeting.RoomId });
				}
				catch
				{
				}
			}
		}
		catch (Exception ex)
		{
			Console.WriteLine($"Error checking participants on leave: {ex.Message}");
		}
	}

	public async Task<List<MeetingChatMessageDTO>> GetChatMessages(
		TokenTenantDTO tenant, int meetingId, string classId, string userId)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var meeting = await _meetingRepository.GetMeetingById(meetingId)
			?? throw new Exception("Meeting not found");

		if (meeting.ClassId != resolvedClassId)
			throw new InvalidClassException();

		var chatMessages = await _meetingRepository.GetChatMessages(meetingId);

		return chatMessages.Select(c => new MeetingChatMessageDTO
		{
			Id = c.Id,
			MeetingId = c.MeetingId,
			SenderId = c.SenderId,
			SenderName = c.SenderName,
			Message = c.Message,
			SentAt = c.SentAt
		}).ToList();
	}

	public async Task<MeetingChatMessageDTO> SendChatMessage(
		TokenTenantDTO tenant, int meetingId, string classId, string userId, string userName, string message)
	{
		var resolvedClassId = await ResolveClassIdForUser(tenant, classId, userId);

		var meeting = await _meetingRepository.GetMeetingById(meetingId)
			?? throw new Exception("Meeting not found");

		if (meeting.ClassId != resolvedClassId)
			throw new InvalidClassException();

		var chatMessage = await _meetingRepository.AddChatMessage(meetingId, userId, userName, message);

		return new MeetingChatMessageDTO
		{
			Id = chatMessage.Id,
			MeetingId = chatMessage.MeetingId,
			SenderId = chatMessage.SenderId,
			SenderName = chatMessage.SenderName,
			Message = chatMessage.Message,
			SentAt = chatMessage.SentAt
		};
	}
}
