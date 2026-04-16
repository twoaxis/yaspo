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

	public async Task CreateSingleClassTenant(string userId, string name, string plan)
	{
		var tenantId = Guid.NewGuid().ToString();
		await _tenantRepository.CreateTenant(tenantId, name, TenantType.SINGLE_CLASS);

		var classId = Guid.NewGuid().ToString();
		await _classRepository.CreateClass(classId, name, tenantId);

		await _userRepository.SetUserTenant(userId, tenantId);
		await _userRepository.AddUserToClass(userId, classId);

	}

	public async Task CreateOrganizationTenant(string userId, string name)
	{
		var tenantId = Guid.NewGuid().ToString();
		await _tenantRepository.CreateTenant(tenantId, name, TenantType.ORGANIZATION);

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
