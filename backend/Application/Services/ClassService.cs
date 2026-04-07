using Application.DTOs.Class;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class ClassService(
	IClassRepository classRepository,
	ITenantRepository tenantRepository,
	IUserRepository userRepository)
{
	private readonly IClassRepository _classRepository = classRepository;
	private readonly ITenantRepository _tenantRepository = tenantRepository;
	private readonly IUserRepository _userRepository = userRepository;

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

	public async Task AssignStudentToClass(string tenantId, string classId, string studentId)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
		var classEntity = await _classRepository.GetClassById(classId, tenantId) ?? throw new InvalidClassException();

		var student = await _userRepository.GetUserById(studentId) ?? throw new UserNotFoundException();
		if (student.TenantId != tenantId) throw new InvalidTenantException();
		if (student.Type != UserType.STUDENT) throw new InvalidUserTypeException();

		var isUserInClass = await _userRepository.IsUserInClass(studentId, classId);
		if (!isUserInClass)
		{
			await _userRepository.AddUserToClass(studentId, classId);
		}
	}

	public async Task RemoveStudentFromClass(string tenantId, string classId, string studentId)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
		var classEntity = await _classRepository.GetClassById(classId, tenantId) ?? throw new InvalidClassException();

		var student = await _userRepository.GetUserById(studentId) ?? throw new UserNotFoundException();
		if (student.TenantId != tenantId) throw new InvalidTenantException();
		if (student.Type != UserType.STUDENT) throw new InvalidUserTypeException();

		var isUserInClass = await _userRepository.IsUserInClass(studentId, classId);
		if (isUserInClass)
		{
			await _userRepository.RemoveUserFromClass(studentId, classId);
		}
	}

	public async Task AssignStaffToClass(string tenantId, string classId, string staffId)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
		var classEntity = await _classRepository.GetClassById(classId, tenantId) ?? throw new InvalidClassException();

		var staff = await _userRepository.GetUserById(staffId) ?? throw new UserNotFoundException();
		if (staff.TenantId != tenantId) throw new InvalidTenantException();
		if (staff.Type != UserType.STAFF) throw new InvalidUserTypeException();

		var isEducator = staff.Permissions.Any(p => p.Type == PermissionType.EDUCATOR);
		if (!isEducator) throw new InvalidPermissionException();

		var isUserInClass = await _userRepository.IsUserInClass(staffId, classId);
		if (!isUserInClass)
		{
			await _userRepository.AddUserToClass(staffId, classId);
		}
	}

	public async Task RemoveStaffFromClass(string tenantId, string classId, string staffId)
	{
		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
		var classEntity = await _classRepository.GetClassById(classId, tenantId) ?? throw new InvalidClassException();

		var staff = await _userRepository.GetUserById(staffId) ?? throw new UserNotFoundException();
		if (staff.TenantId != tenantId) throw new InvalidTenantException();
		if (staff.Type != UserType.STAFF) throw new InvalidUserTypeException();

		var isEducator = staff.Permissions.Any(p => p.Type == PermissionType.EDUCATOR);
		if (!isEducator) throw new InvalidPermissionException();

		var isUserInClass = await _userRepository.IsUserInClass(staffId, classId);
		if (isUserInClass)
		{
			await _userRepository.RemoveUserFromClass(staffId, classId);
		}
	}
}
