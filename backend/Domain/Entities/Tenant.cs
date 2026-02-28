using Domain.Enums;

namespace Domain.Entities;
public class Tenant
{
	public string Id { get; set; } = null!;
	public string Name { get; set; } = null!;
	public TenantType? Type { get; set; }
	public string Plan { get; set; } = null!;
	public Tenant() { }

	public Tenant(string id, string name, TenantType type ,string plan)
	{
		Id = id;
		Name = name;
		Type = type;
		Plan = plan;

	}
}
