namespace Domain.Entities;

public class PaymentCard
{
    public string Id { get; set; } = null!;
    public string CardNumber { get; set; } = null!; // Mock storage
    public string Expiry { get; set; } = null!;
    public string Cvv { get; set; } = null!;
    public string CardholderName { get; set; } = null!;
    public string TenantId { get; set; } = null!;
    public Tenant Tenant { get; set; } = null!;
}
