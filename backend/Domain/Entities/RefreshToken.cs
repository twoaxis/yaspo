namespace Domain.Entities;

public class RefreshToken
{
    public required string Token { get; set; }
    public required string UserId { get; set; }
    public required User User { get; set; } 

    public RefreshToken() { }

}
