namespace Domain.Entities;

using Domain.Enums;

public class User
{
    public string Id { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public string Email { get; private set; } = null!;
    public string Password { get; private set; } = null!;

    public int? TenantId { get; private set; }
    public Tenant? Tenant { get; private set; }

    public UserType Type { get; private set; }

    private User() { }

    public User(string id, string name, string email, string password, UserType type, int? tenantId)
    {
        Id = id;
        Name = name;
        Email = email;
        Password = password;
        Type = type;
        TenantId = tenantId;
    }
}
