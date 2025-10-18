namespace Domain.Entities;

using Domain.Enums;

public class User
{
    public string Id { get; private set; } = null!;
    public string Name { get; private set; } = null!;
    public string Email { get; private set; } = null!;
    public bool EmailVerified { get; set; } = false;
    public string Password { get; private set; } = null!;
    public string? TenantId { get; private set; }
    public Tenant? Tenant { get; private set; }

    public UserType Type { get; private set; }

    public ICollection<Permission> Permissions { get; set; } = [];

    public ICollection<Class> Classes { get; set; } = [];

    private User() { }

    public User(string id, string name, string email, string password, UserType type, string? tenantId, ICollection<Permission> permissions)
    {
        Id = id;
        Name = name;
        Email = email;
        Password = password;
        Type = type;
        TenantId = tenantId;
        Permissions = permissions;
    }
}
