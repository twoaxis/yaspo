namespace Domain.Entities; 

public class FcmToken   
{
    public string UserId { get; set; } = null!;
    public string Token { get; set; } = null!;
    public User User { get; set; }

    public FcmToken()
    {
        
    }
    public FcmToken( string userId , string token)
    {
        UserId= userId; 
        Token = token;
    }

}
