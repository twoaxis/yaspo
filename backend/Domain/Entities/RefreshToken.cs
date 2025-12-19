namespace Domain.Entities;

public class RefreshToken
{
	public string Token { get; set; } = null!;
	public string UserId { get; set; } = null!;
	public DateTime ExpiresAt = DateTime.UtcNow.AddMonths(1);
	public User User { get; set; } = null!;

	public RefreshToken() { }

	public RefreshToken(string token, string userId, DateTime expiresAt)
	{
		Token = token;
		UserId = userId;
		ExpiresAt = expiresAt; 
	}
}
