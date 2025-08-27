namespace Domain.Entities;

using Domain.Enums;

public class User
{
    public int Id { get; private set; }
    public string Name { get; private set; } = null!;
    public string Email { get; private set; } = null!;
    public string Password { get; private set; } = null!;

    public int? TenantId { get; private set; }
    public Tenant? Tenant { get; private set; }

    public UserType Type { get; private set; }

    private User() { }

    public User(string name, string email, string password, UserType type)
    {
        Name = name;
        Email = email;
        Password = password;
        Type = type;
    }
}
