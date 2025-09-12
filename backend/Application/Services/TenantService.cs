using Domain.Enums;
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

	}
}
