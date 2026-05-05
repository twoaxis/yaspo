using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class TenantService(ITenantRepository tenantRepository, IUserRepository userRepository, IClassRepository classRepository)
{
	private readonly ITenantRepository _tenantRepository = tenantRepository;
	private readonly IUserRepository _userRepository = userRepository;
	private readonly IClassRepository _classRepository = classRepository;

	public async Task CreateSingleClassTenant(string userId, string name, string plan, Application.DTOs.Tenant.PaymentCardDTO cardDto)
	{
		var tenantId = Guid.NewGuid().ToString();
		await _tenantRepository.CreateTenant(tenantId, name, TenantType.SINGLE_CLASS, plan, DateTime.UtcNow.AddMonths(1));

		var paymentCard = new PaymentCard
		{
			Id = Guid.NewGuid().ToString(),
			CardNumber = cardDto.CardNumber,
			Expiry = cardDto.Expiry,
			Cvv = cardDto.Cvv,
			CardholderName = cardDto.CardholderName,
			TenantId = tenantId
		};
		await _tenantRepository.SetPaymentCard(tenantId, paymentCard);

		var classId = Guid.NewGuid().ToString();
		await _classRepository.CreateClass(classId, name, tenantId);

		await _userRepository.SetUserTenant(userId, tenantId);
		await _userRepository.AddUserToClass(userId, classId);

	}

	public async Task CreateOrganizationTenant(string userId, string name, string plan, Application.DTOs.Tenant.PaymentCardDTO cardDto)
	{
		var tenantId = Guid.NewGuid().ToString();
		await _tenantRepository.CreateTenant(tenantId, name, TenantType.ORGANIZATION, plan, DateTime.UtcNow.AddMonths(1));

		var paymentCard = new PaymentCard
		{
			Id = Guid.NewGuid().ToString(),
			CardNumber = cardDto.CardNumber,
			Expiry = cardDto.Expiry,
			Cvv = cardDto.Cvv,
			CardholderName = cardDto.CardholderName,
			TenantId = tenantId
		};
		await _tenantRepository.SetPaymentCard(tenantId, paymentCard);

		await _userRepository.SetUserTenant(userId, tenantId);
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

	public async Task<object> GetBillingDetails(string tenantId)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
		var card = await _tenantRepository.GetPaymentCardByTenantId(tenantId);

		return new {
			plan = tenant.Plan,
			nextPaymentDate = tenant.NextPaymentDate,
			isCancelled = tenant.IsCancelled,
			card = card != null ? new {
				cardNumber = card.CardNumber,
				expiry = card.Expiry,
				cardholderName = card.CardholderName
			} : null
		};
	}

	public async Task UpdatePaymentCard(string tenantId, Application.DTOs.Tenant.PaymentCardDTO cardDto)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
		var paymentCard = new PaymentCard
		{
			Id = Guid.NewGuid().ToString(),
			CardNumber = cardDto.CardNumber,
			Expiry = cardDto.Expiry,
			Cvv = cardDto.Cvv,
			CardholderName = cardDto.CardholderName,
			TenantId = tenantId
		};
		await _tenantRepository.SetPaymentCard(tenantId, paymentCard);
	}

	public async Task UpdatePlan(string tenantId, string plan)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
		await _tenantRepository.UpdatePlan(tenantId, plan);
	}

	public async Task CancelSubscription(string tenantId)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
		await _tenantRepository.CancelSubscription(tenantId);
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
