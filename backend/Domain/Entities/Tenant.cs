using Domain.Enums;

namespace Domain.Entities; 

public class Tenant
{
    public int Id { get; set; }
    public string Name { get; set; } = null!;
    public TenantType? Type { get; set; }

    private Tenant() { }

    public Tenant(string name, TenantType type)
    {
        Name = name;
        Type = type;
    }
}
