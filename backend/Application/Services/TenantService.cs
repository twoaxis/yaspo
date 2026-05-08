using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class TenantService(ITenantRepository tenantRepository, IUserRepository userRepository, IClassRepository classRepository, IEmailProvider emailProvider)
{
	private readonly ITenantRepository _tenantRepository = tenantRepository;
	private readonly IUserRepository _userRepository = userRepository;
	private readonly IClassRepository _classRepository = classRepository;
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

	private async Task SendReceipt(string email, string plan, double amount, string last4)
	{
		var body = $"**Transaction ID:** {Guid.NewGuid()}\n" +
				   $"**Plan:** {plan}\n" +
				   $"**Amount:** ${amount:F2}\n" +
				   $"**Date:** {DateTime.UtcNow:yyyy-MM-dd HH:mm:ss} UTC\n" +
				   $"**Card:** **** **** **** {last4}";

		_emailProvider.SendEmail(email, "Payment Receipt", body);
	}

	public async Task CreateSingleClassTenant(string userId, string name, string planStr, string cardNumber, string expiry, string cvv, string holderName)
	{
		ValidateMockPayment(cardNumber, expiry, cvv, holderName);

		var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();
		var plan = planStr.ToLower() switch
		{
			"basic" => SubscriptionPlan.BASIC,
			"pro" => SubscriptionPlan.PRO,
			"premium" => SubscriptionPlan.PREMIUM,
			_ => throw new InvalidTenantException("Invalid plan selected.")
		};

		var amount = plan switch
		{
			SubscriptionPlan.BASIC => 9.99,
			SubscriptionPlan.PRO => 19.99,
			SubscriptionPlan.PREMIUM => 49.99,
			_ => 0
		};

		var tenantId = Guid.NewGuid().ToString();
		await _tenantRepository.CreateTenant(
			tenantId, 
			name, 
			TenantType.SINGLE_CLASS, 
			plan, 
			"ACTIVE", 
			DateTime.UtcNow.AddMonths(1), 
			"Visa", 
			cardNumber.Substring(cardNumber.Length - 4), 
			expiry, 
			holderName
		);

		var classId = Guid.NewGuid().ToString();
		await _classRepository.CreateClass(classId, name, tenantId);

		await _userRepository.SetUserTenant(userId, tenantId);
		await _userRepository.AddUserToClass(userId, classId);

		await SendReceipt(user.Email, plan.ToString(), amount, cardNumber.Substring(cardNumber.Length - 4));
	}

	public async Task CreateOrganizationTenant(string userId, string name, string planStr, string cardNumber, string expiry, string cvv, string holderName)
	{
		ValidateMockPayment(cardNumber, expiry, cvv, holderName);

		var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();
		var plan = planStr.ToLower() switch
		{
			"starter" => SubscriptionPlan.STARTER,
			"growth" => SubscriptionPlan.GROWTH,
			"enterprise" => SubscriptionPlan.ENTERPRISE,
			_ => throw new InvalidTenantException("Invalid plan selected.")
		};

		var amount = plan switch
		{
			SubscriptionPlan.STARTER => 49.99,
			SubscriptionPlan.GROWTH => 99.99,
			SubscriptionPlan.ENTERPRISE => 249.99,
			_ => 0
		};

		var tenantId = Guid.NewGuid().ToString();
		await _tenantRepository.CreateTenant(
			tenantId, 
			name, 
			TenantType.ORGANIZATION, 
			plan, 
			"ACTIVE", 
			DateTime.UtcNow.AddMonths(1), 
			"Visa", 
			cardNumber.Substring(cardNumber.Length - 4), 
			expiry, 
			holderName
		);

		await _userRepository.SetUserTenant(userId, tenantId);

		await SendReceipt(user.Email, plan.ToString(), amount, cardNumber.Substring(cardNumber.Length - 4));
	}

	public async Task DeleteTenant(string userId, string tenantId, string password)
	{
		var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();

		if (!BCrypt.Net.BCrypt.Verify(password, user.Password))
			throw new InvalidCredentialsException();


		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		foreach (var c in classes)
		{
			await _userRepository.RemoveUserFromClass(userId, c.Id);
		}


		if (tenant.Type == TenantType.SINGLE_CLASS)
		{
			await DeleteSingleClass(tenant);
		}
		else if (tenant.Type == TenantType.ORGANIZATION)
		{
			await DeleteOrganization(tenant);
		}
	}
	public async Task UpdateTenant(string tenantId, string name)
	{
		await _tenantRepository.SetTenantName(tenantId, name);
		await _classRepository.UpdateClassesNameByTenantId(tenantId, name);
	}

	public async Task<Tenant?> GetTenantById(string tenantId)
	{
		return await _tenantRepository.GetTenantById(tenantId);
	}

	private async Task DeleteSingleClass(Tenant tenant)
	{
		await _classRepository.DeleteClassesByTenantId(tenant.Id);
		await _userRepository.DeleteUsersByTenantId(tenant.Id);
		await _tenantRepository.DeleteTenant(tenant.Id);

		// TODO: Delete all resources for tenant.
	}

	private async Task DeleteOrganization(Tenant tenant)
	{
		await _classRepository.DeleteClassesByTenantId(tenant.Id);
		await _userRepository.DeleteUsersByTenantId(tenant.Id);
		await _tenantRepository.DeleteTenant(tenant.Id);

		// TODO: Delete all resources for tenant.
	}
	
}
