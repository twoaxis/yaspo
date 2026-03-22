using Application.DTOs.Class;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class ClassService(
	IClassRepository classRepository,
	ITenantRepository tenantRepository)
{
	private readonly IClassRepository _classRepository = classRepository;
	private readonly ITenantRepository _tenantRepository = tenantRepository;

	public async Task<List<ClassDTO>> GetClasses(string tenantId)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		return classes.Select(c => new ClassDTO
		{
			Id = c.Id,
			Name = c.Name
		}).ToList();
	}

	public async Task<ClassDTO> GetClassById(string id, string tenantId)
	{
		var c = await _classRepository.GetClassById(id, tenantId) ?? throw new InvalidClassException();
		return new ClassDTO
		{
			Id = c.Id,
			Name = c.Name
		};
	}

	public async Task<string> CreateClass(string tenantId, string name)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();

		if (tenant.Type != TenantType.ORGANIZATION)
		{
			throw new InvalidTenantException();
		}

		var id = Guid.NewGuid().ToString();
		await _classRepository.CreateClass(id, name, tenantId);
		return id;
	}

	public async Task UpdateClass(string id, string tenantId, string name)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();

		if (tenant.Type != TenantType.ORGANIZATION)
		{
			throw new InvalidTenantException();
		}

		var classEntity = await _classRepository.GetClassById(id, tenantId) ?? throw new InvalidClassException();

		await _classRepository.UpdateClass(id, tenantId, name);
	}

	public async Task DeleteClass(string id, string tenantId)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();

		if (tenant.Type != TenantType.ORGANIZATION)
		{
			throw new InvalidTenantException();
		}

		var classEntity = await _classRepository.GetClassById(id, tenantId) ?? throw new InvalidClassException();

		await _classRepository.DeleteClass(id, tenantId);
	}
}
