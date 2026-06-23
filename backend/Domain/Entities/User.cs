namespace Domain.Entities;

using Domain.Enums;

public class User
{
    public string Id { get;  set; } = null!;
    public string Name { get;  set; } = null!;
    public string Email { get;  set; } = null!;
    public string Password { get;  set; } = null!;
    public string? TenantId { get;  set; }
    public Tenant? Tenant { get;  set; }

    public UserType Type { get;  set; }
	public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
	public bool IsEmailVerified { get; set; } = false;

	public ICollection<Permission> Permissions { get; set; } = [];

    public ICollection<Class> Classes { get; set; } = [];

    public User() { }

    public User(string id, string name, string email, string password, UserType type, string? tenantId, DateTime createdAt, ICollection<Permission> permissions)
    {
        Id = id;
        Name = name;
        Email = email;
        Password = password;
        Type = type;
        TenantId = tenantId;
        Permissions = permissions;
		CreatedAt = createdAt;
	}


}
