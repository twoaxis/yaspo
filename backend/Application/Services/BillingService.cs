using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class BillingService(ITenantRepository tenantRepository, IUserRepository userRepository, IEmailProvider emailProvider)
{
    private readonly ITenantRepository _tenantRepository = tenantRepository;
    private readonly IUserRepository _userRepository = userRepository;
    private readonly IEmailProvider _emailProvider = emailProvider;

    private void ValidateMockPayment(string cardNumber, string expiry, string cvv, string name)
    {
        if (cardNumber.Replace(" ", "") != "1234123412341234" ||
            expiry != "06/2026" ||
            cvv != "123" ||
            name != "Mohamed Eldahtoury")
        {
            throw new PaymentFailedException();
        }
    }

    private async Task SendReceipt(string email, string subject, string plan, double amount, string last4)
    {
        var body = $"**Transaction ID:** {Guid.NewGuid()}\n" +
                   $"**Plan:** {plan}\n" +
                   $"**Amount:** ${amount:F2}\n" +
                   $"**Date:** {DateTime.UtcNow:yyyy-MM-dd HH:mm:ss} UTC\n" +
                   $"**Card:** **** **** **** {last4}";

        _emailProvider.SendEmail(email, subject, body);
    }

    public async Task UpdateCard(string tenantId, string userId, string cardNumber, string expiry, string cvv, string holderName)
    {
        ValidateMockPayment(cardNumber, expiry, cvv, holderName);

        var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();
        
        await _tenantRepository.UpdateCard(
            tenantId, 
            "Visa", 
            cardNumber.Substring(cardNumber.Length - 4), 
            expiry, 
            holderName
        );

        // Notify user about card update (mocking a $0 verification or just a notification)
        _emailProvider.SendEmail(user.Email, "Payment Method Updated", $"Your payment method ending in {cardNumber.Substring(cardNumber.Length - 4)} has been updated successfully.");
    }

    public async Task CancelSubscription(string tenantId, string userId)
    {
        var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
        var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();

        await _tenantRepository.UpdateSubscription(tenantId, tenant.Plan!.Value, "CANCELED", tenant.NextBillingDate);

        _emailProvider.SendEmail(user.Email, "Subscription Canceled", $"Your subscription for {tenant.Name} has been canceled. It will remain active until {tenant.NextBillingDate:MMMM dd, yyyy}.");
    }

    public async Task ChangePlan(string tenantId, string userId, string newPlanStr)
    {
        var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
        var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();

        SubscriptionPlan newPlan;
        double amount = 0;

        if (tenant.Type == TenantType.SINGLE_CLASS)
        {
            newPlan = newPlanStr.ToLower() switch
            {
                "basic" => SubscriptionPlan.BASIC,
                "pro" => SubscriptionPlan.PRO,
                "premium" => SubscriptionPlan.PREMIUM,
                _ => throw new InvalidTenantException()
            };
            amount = newPlan switch
            {
                SubscriptionPlan.BASIC => 9.99,
                SubscriptionPlan.PRO => 19.99,
                SubscriptionPlan.PREMIUM => 49.99,
                _ => 0
            };
        }
        else
        {
            newPlan = newPlanStr.ToLower() switch
            {
                "starter" => SubscriptionPlan.STARTER,
                "growth" => SubscriptionPlan.GROWTH,
                "enterprise" => SubscriptionPlan.ENTERPRISE,
                "custom" => SubscriptionPlan.CUSTOM,
                _ => throw new InvalidOperationException()
            };
        }

        amount = newPlan switch
        {
            SubscriptionPlan.STARTER => 99.99,
            SubscriptionPlan.GROWTH => 199.99,
            SubscriptionPlan.ENTERPRISE => 499.99,
            SubscriptionPlan.CUSTOM => 0.0,
            _ => throw new InvalidOperationException()
        };

        await _tenantRepository.UpdateSubscription(tenantId, newPlan, "ACTIVE", DateTime.UtcNow.AddMonths(1));

        await SendReceipt(user.Email, "Plan Changed & New Invoice", newPlan.ToString(), amount, tenant.Last4!);
    }
}
