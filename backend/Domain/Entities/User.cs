namespace Domain.Entities;

using Domain.Enums;

public class User
{
    public string Id { get;  set; } = null!;
    public string Name { get;  set; } = null!;
    public string Email { get;  set; } = null!;
    public string Password { get;  set; } = null!;
    public string? Title { get; set; } = null!;
    public string? TenantId { get;  set; }
    public Tenant? Tenant { get;  set; }

    public UserType Type { get;  set; }

    public ICollection<Permission> Permissions { get; set; } = [];

    public ICollection<Class> Classes { get; set; } = [];

    public User() { }

    public User(string id, string name,string email, string password, UserType type, string? tenantId, ICollection<Permission> permissions)
    {
        Id = id;
        Name = name;
        Email = email;
        Password = password;
        Type = type;
        TenantId = tenantId;
        Permissions = permissions;
    }

    public User(string id, string name,string? title, string email, string password, UserType type, string? tenantId, ICollection<Permission> permissions)
    {
        Id = id;
        Name = name;
        Title = title;
        Email = email;
        Password = password;
        Type = type;
        TenantId = tenantId;
        Permissions = permissions;
    }


}
