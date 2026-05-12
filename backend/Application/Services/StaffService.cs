using Application.DTOs.Staff;
using Application.DTOs.User;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class StaffService(IUserRepository userRepository, IEmailProvider emailProvider, IRefreshTokenRepository refreshTokenRepository, IClassRepository classRepository)
{
    private readonly IUserRepository _userRepository = userRepository;
    private readonly IEmailProvider _emailProvider = emailProvider;
    private readonly IRefreshTokenRepository _refreshTokenRepository = refreshTokenRepository;
	private readonly IClassRepository _classRepository = classRepository;

	public async Task<List<StaffDTO>> GetStaff(string tenantId)
	{
		var staffMembers = await _userRepository.GetAllStaffByTenantId(tenantId);

		List<StaffDTO> list = [];
   

		foreach (var user in staffMembers)
		{

            var permissions = user.Permissions.Select(p => p.Type.ToString()).ToList();

            list.Add(new StaffDTO()
            {
                Id = user.Id,
                Name = user.Name,
                Email = user.Email,
                Permissions = permissions,
                CreatedAt = user.CreatedAt
            }); 
		}

		return list;
	}

	public async Task<StaffDTO> GetStaff(string tenantId, string staffId)
	{
		var staff = await _userRepository.GetUserById(staffId) ?? throw new UserNotFoundException();

		if (staff.TenantId != tenantId)
			throw new InvalidTenantException();

		if (staff.Type != UserType.STAFF)
			throw new InvalidUserTypeException();

		return new StaffDTO()
		{
			Id = staff.Id,
			Name = staff.Name,
			Email = staff.Email,
			CreatedAt = staff.CreatedAt,
			Permissions = staff.Permissions.Select(p => p.Type.ToString()).ToList()
		};
	}

	public async Task<string> AddStaff(string tenantName, string tenantId, TenantType tenantType, string name, string email, bool autogeneratePassword, string password, bool sendInstructions, ICollection<string> permissions)
    {

		var existingStaff = await _userRepository.GetUserByEmail(email);
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		if(existingStaff != null)
			 throw new UserExistsException(); // my fault 

        string userPassword;
        if (autogeneratePassword)
        {
            userPassword = GenerateRandomPassword();
        }
        else
        {
            if (string.IsNullOrEmpty(password))
            {
                throw new InvalidCredentialsException();
            }
            userPassword = password;
        }

        var uuid = Guid.NewGuid().ToString();
        var hashedPassword = BCrypt.Net.BCrypt.HashPassword(userPassword, 10);

		List<Permission> Permissions = [];

		if (permissions != null)
		{
			foreach (var p in permissions)
			{
				if (!Enum.TryParse<PermissionType>(p, true, out var parsed))
					throw new InvalidPermissionException();

				Permissions.Add(new Permission
				{
					Type = parsed,
					UserId = uuid
				});
			}
		}
		
        await _userRepository.CreateUser(uuid, name, email, hashedPassword, UserType.STAFF, tenantId.ToString(), DateTime.UtcNow,Permissions);

		if (tenantType == TenantType.SINGLE_CLASS && classes.Count > 0)
		{
			await _userRepository.AddUserToClass(uuid, classes[0].Id);
		}

		if (autogeneratePassword || sendInstructions)
        {
            _emailProvider.SendEmail(email, "Access", $"You've been added to {tenantName} as a staff. Here's your password: {userPassword}");
        }
        return uuid;
    }
	public async Task<List<string>> AddStaffs(string tenantName, string tenantId, TenantType tenantType, List<AddStaffRequestDTO> staffMembers)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		foreach (var staff in staffMembers)
		{
			var existingStaff = await _userRepository.GetUserByEmail(staff.Email);
			if (existingStaff != null)
			{
				throw new UserExistsException();
			}

			if (!staff.AutogeneratePassword && string.IsNullOrEmpty(staff.Password))
			{
				throw new InvalidCredentialsException();
			}

			if (staff.Permissions != null)
			{
				foreach (var p in staff.Permissions)
				{
					if (!Enum.TryParse<PermissionType>(p, true, out _))
						throw new InvalidPermissionException();
				}
			}
		}

		var uuids = new List<string>();

		foreach (var staff in staffMembers)
		{
			string userPassword;

			if (staff.AutogeneratePassword)
			{
				userPassword = GenerateRandomPassword();
			}
			else
			{
				userPassword = staff.Password;
			}

			var uuid = Guid.NewGuid().ToString();
			var hashedPassword = BCrypt.Net.BCrypt.HashPassword(userPassword, 10);

			List<Permission> permissions = [];

			if (staff.Permissions != null)
			{
				foreach (var p in staff.Permissions)
				{
					Enum.TryParse<PermissionType>(p, true, out var parsed);

					permissions.Add(new Permission
					{
						Type = parsed,
						UserId = uuid
					});
				}
			}

			await _userRepository.CreateUser(uuid, staff.Name, staff.Email, hashedPassword, UserType.STAFF, tenantId.ToString(), DateTime.UtcNow, permissions);

			if (tenantType == TenantType.SINGLE_CLASS && classes.Count > 0)
			{
				await _userRepository.AddUserToClass(uuid, classes[0].Id);
			}

			if (staff.AutogeneratePassword || staff.SendInstructions)
			{
				_emailProvider.SendEmail(staff.Email, "Access", $"You've been added to {tenantName} as a staff. Here's your password: {userPassword}");
			}

			uuids.Add(uuid);
		}

		return uuids;
	}

	public async Task AssignClasses(string tenantId, string staffId, IEnumerable<string> classIds)
	{
		var staff = await _userRepository.GetUserById(staffId) ?? throw new UserNotFoundException();

		if (staff.TenantId != tenantId)
			throw new InvalidTenantException();

		if (staff.Type != UserType.STAFF)
			throw new InvalidUserTypeException();

		if (!staff.Permissions.Any(p => p.Type == PermissionType.EDUCATOR))
		{
			throw new InvalidPermissionException();
		}

		var tenantClasses = await _classRepository.GetAllClassesByTenantId(tenantId);
		var tenantClassIds = tenantClasses.Select(c => c.Id).ToList();

		if (classIds.Any(id => !tenantClassIds.Contains(id)))
		{
			throw new InvalidClassException();
		}

		await _userRepository.SetUserClasses(staffId, classIds);
	}

    public async Task UpdateStaffInfo(string staffId, string tenantId, string? name, string? email, ICollection<string>? permissions)
    {
        var existingStaff = await _userRepository.GetUserById(staffId) ?? throw new UserNotFoundException();

        if (existingStaff.TenantId != tenantId)
        {
            throw new InvalidTenantException();
        }
        if (existingStaff.Type != UserType.STAFF)
        {
            throw new InvalidUserTypeException();
        }

        var updatedName = string.IsNullOrEmpty(name) ? existingStaff.Name : name;
        var updatedEmail = string.IsNullOrEmpty(email) ? existingStaff.Email : email;

        if (!string.IsNullOrEmpty(email))
        {
            var userByEmail = await _userRepository.GetUserByEmail(email);
            if (userByEmail != null && userByEmail.Id != staffId)
            {
                throw new UserExistsException();
            }
        }


        List<Permission> Permissions = new List<Permission>();

        if (permissions == null || permissions.Count == 0)
        {
            Permissions = existingStaff.Permissions.ToList();
        }
        else
        {
            foreach (var p in permissions)
            {
                if (!Enum.TryParse<PermissionType>(p, true, out var parsed))
                    throw new InvalidPermissionException();

                Permissions.Add(new Permission
                {
                    Type = parsed,
                    UserId = staffId
                });
            }
        }
        await _userRepository.UpdateUser(staffId, updatedName, updatedEmail, existingStaff.Password, Permissions);
    }

    public async Task ResetStaffPassword(string staffId, string tenantId, string tenantName, bool autogeneratePassword, string? password, bool sendInstructions)
    {
        var existingStaff = await _userRepository.GetUserById(staffId) ?? throw new UserNotFoundException();

        if (existingStaff.TenantId != tenantId)
        {
            throw new InvalidTenantException();
        }
        if (existingStaff.Type != UserType.STAFF)
        {
            throw new InvalidUserTypeException();
        }

        string newPassword;
        if (autogeneratePassword)
        {
            newPassword = GenerateRandomPassword();
        }
        else
        {
            if (string.IsNullOrEmpty(password))
            {
                throw new InvalidCredentialsException();
            }
            newPassword = password;
        }
        var hashedPassword = BCrypt.Net.BCrypt.HashPassword(newPassword, 10);

        if (autogeneratePassword || sendInstructions)
        {
            _emailProvider.SendEmail(existingStaff.Email, "Password Changed", $"Your password for {tenantName} has been changed. Your new password is: {newPassword}");
        }

        await _userRepository.SetUserPassword(staffId, hashedPassword);
    }



    public async Task DeleteStaff(string staffId, string tenantId)
    {
		var existingStaff = await _userRepository.GetUserById(staffId);
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		
		if (existingStaff == null)
        {
            throw new UserNotFoundException();
        }
        if (existingStaff.TenantId != tenantId)
        {
            throw new InvalidTenantException();
        }
        if(existingStaff.Type != UserType.STAFF)
        {
            throw new InvalidUserTypeException();
        }

        await _refreshTokenRepository.DeleteTokensByUserId(staffId);
		
		if (existingStaff.Tenant!.Type == TenantType.SINGLE_CLASS)
		{
			if (classes.Count > 0)
			{
				await _userRepository.RemoveUserFromClass(staffId, classes[0].Id);
			}
		}
		else if (existingStaff.Tenant!.Type == TenantType.ORGANIZATION)
		{
			await _userRepository.SetUserClasses(staffId, []);
		}

		await _userRepository.DeleteUser(staffId);

    }

	public async Task<List<UserClassDTO>> GetStaffClasses(string tenantId, string staffId)
	{
		var staff = await _userRepository.GetUserById(staffId) ?? throw new UserNotFoundException();

		if (staff.TenantId != tenantId)
			throw new InvalidTenantException();

		if (staff.Type != UserType.STAFF)
			throw new InvalidUserTypeException();

		if (!staff.Permissions.Any(p => p.Type == PermissionType.EDUCATOR))
		{
			throw new InvalidPermissionException();
		}

		return staff.Classes.Select(c => new UserClassDTO
		{
			Id = c.Id,
			Name = c.Name
		}).ToList();
	}

    private string GenerateRandomPassword()
    {
		return StudentService.GenerateRandomPassword();
    }
}
