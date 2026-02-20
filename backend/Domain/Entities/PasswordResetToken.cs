

namespace Domain.Entities
{
	public class PasswordResetToken
	{
		public string Id { get; set; } = null!;
		public string Code { get; set; } = null!;
		public DateTime ExpiredAt { get; set; }
		public string UserId { get; set; } = null!;
		public User User { get; set; } = null!;
	}
}
