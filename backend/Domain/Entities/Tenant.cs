using Domain.Enums;

namespace Domain.Entities;
public class Tenant
{
	public string Id { get; set; } = null!;
	public string Name { get; set; } = null!;
	public TenantType? Type { get; set; }

	// Subscription Fields
	public SubscriptionPlan? Plan { get; set; }
	public string? SubscriptionStatus { get; set; } // ACTIVE, CANCELED, PAST_DUE
	public DateTime? NextBillingDate { get; set; }
	
	// Mock Card Info
	public string? CardBrand { get; set; }
	public string? Last4 { get; set; }
	public string? CardExpiry { get; set; }
	public string? CardHolderName { get; set; }

	public Tenant() { }

	public Tenant(string id, string name, TenantType type)
	{
		Id = id;
		Name = name;
		Type = type;
	}

	public Tenant(string id, string name, TenantType type, SubscriptionPlan plan, string status, DateTime? nextBillingDate)
	{
		Id = id;
		Name = name;
		Type = type;
		Plan = plan;
		SubscriptionStatus = status;
		NextBillingDate = nextBillingDate;
	}
}
