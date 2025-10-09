using Domain.Enums;

namespace Domain.Entities;

public class Permission
{
	public int Id { get; set; }

	public string UserId { get; set; } = null!;
	public User User { get; set; } = null!;

	public PermissionType Type { get; set; }

	public Permission() { }

	public Permission(string userId, PermissionType type)
	{
		UserId = userId;
		Type = type;
	} 
}
