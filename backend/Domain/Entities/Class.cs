namespace Domain.Entities;

public class Class
{
	public string Id { get; set; } = null!;
	public string Name { get; set; } = null!;

	public string TenantId { get; set; } = null!;
	public Tenant Tenant { get; set; } = null!;

	public ICollection<User> Users { get; set; } = [];

	public Class() { }

	public Class(string id, string name, string tenantId)
	{
		Id = id;
		Name = name;
		TenantId = tenantId;
	}
}
