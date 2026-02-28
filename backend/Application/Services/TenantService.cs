using Application.DTOs.Tenant;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Application.Services;

public class TenantService(ITenantRepository tenantRepository, IUserRepository userRepository, IClassRepository classRepository, IServiceProvider serviceProvider)
{
	private readonly ITenantRepository _tenantRepository = tenantRepository;
	private readonly IUserRepository _userRepository = userRepository;
	private readonly IClassRepository _classRepository = classRepository;
	private readonly IServiceProvider _serviceProvider = serviceProvider;

    public async Task<List<SingleClassPlanDTO>> GetAllSingleClassPlans()
    {
        var configuration = _serviceProvider.GetService<IConfiguration>() ?? throw new Exception("Configuration not found");

		var plans = configuration
	           .GetSection("Plans")
	           .GetChildren()
	           .Where(p => p.Key.StartsWith("SINGLE_CLASS_"))
	           .Select(p => new SingleClassPlanDTO
	           {
		          Name = p.GetValue<string>("name")!,
		          Price = p.GetValue<decimal>("price"),
		          Students = p.GetSection("limits").GetValue<int>("students"),
		          Staff = new StaffLimitsDTO
		          {
			             Total = p.GetSection("limits:staff").GetValue<int>("total"),
			             Admins = p.GetSection("limits:staff").GetValue<int>("admins"),
			             Educators = p.GetSection("limits:staff").GetValue<int>("educators")
		          }
	           }).ToList();

		return plans;
    }

	public async Task CreateSingleClassTenant(string userId, string name, string plan)
	{
		var tenantId = Guid.NewGuid().ToString();

		//check the plan exists
		var configuration = _serviceProvider.GetService<IConfiguration>() ?? throw new Exception();
		var planSection = configuration.GetSection("Plans").GetChildren().FirstOrDefault(p => p.Key.StartsWith("SINGLE_CLASS_") && p.GetValue<string>("name") == plan);
		if (planSection == null)
			throw new PlanNotFoundException();

		await _tenantRepository.CreateTenant(tenantId, name, TenantType.SINGLE_CLASS, plan);

		var classId = Guid.NewGuid().ToString();
		await _classRepository.CreateClass(classId, name, tenantId);

		await _userRepository.SetUserTenant(userId, tenantId);
		await _userRepository.AddUserToClass(userId, classId);

	}

	public async Task DeleteTenant(string userId, string tenantId, string password)
	{
		var user = await _userRepository.GetUserById(userId) ?? throw new UserNotFoundException();
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();

		if (!BCrypt.Net.BCrypt.Verify(password, user.Password))
			throw new InvalidCredentialsException();


		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		await _userRepository.RemoveUserFromClass(userId, classes[0].Id);


		if (tenant.Type == TenantType.SINGLE_CLASS)
		{
			await DeleteSingleClass(tenant);
		}

		// TODO: Organization.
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
	
}
