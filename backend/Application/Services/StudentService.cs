using Application.DTOs.Student;
using Application.DTOs.User;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using System;
using System.Security.Cryptography;

namespace Application.Services;

public class StudentService(IUserRepository userRepository, IRefreshTokenRepository refreshTokenRepository, IClassRepository classRepository, IEmailProvider emailProvider, IPlanEnforcementService planEnforcementService)
{
	private readonly IUserRepository _userRepository = userRepository;
	private readonly IRefreshTokenRepository _refreshTokenRepository = refreshTokenRepository;
	private readonly IClassRepository _classRepository = classRepository;
	private readonly IEmailProvider _emailProvider = emailProvider;
	private readonly IPlanEnforcementService _planEnforcementService = planEnforcementService;

	public async Task<List<StudentDTO>> GetStudents(string tenantId)
	{
		var students = await _userRepository.GetAllStudentsByTenantId(tenantId);

		List<StudentDTO> list = [];

		foreach (var student in students)
		{
			list.Add(new StudentDTO() { 
				Id = student.Id,
				Name = student.Name,
				Email = student.Email,
				CreatedAt = student.CreatedAt
			});
		}

		return list;
	}
	public async Task<StudentDTO> GetStudent(string tenantId, string studentId)
	{
		var student = await _userRepository.GetUserById(studentId) ?? throw new UserNotFoundException();

		if(student.TenantId != tenantId)
			throw new InvalidTenantException();

		if(student.Type != UserType.STUDENT) 
			throw new InvalidUserTypeException();

		return new StudentDTO()
		{
			Id = student.Id,
			Name = student.Name,
			Email = student.Email,
			CreatedAt = student.CreatedAt
		};
	}
	public async Task<string> AddStudent(string tenantName, string tenantId, TenantType tenantType, string name, string email, bool autogeneratePassword, string password, bool sendInstructions)
	{
		var existingStudent = await _userRepository.GetUserByEmail(email);
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		await _planEnforcementService.CheckStudentLimitAsync(tenantId);

		if (existingStudent != null)
		{
			throw new UserExistsException();
		}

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

		await _userRepository.CreateUser(uuid, name, email, hashedPassword, UserType.STUDENT, tenantId.ToString(), DateTime.UtcNow, []);
		await _userRepository.SetEmailVerified(uuid, true);

		if(tenantType == TenantType.SINGLE_CLASS && classes.Count > 0)
		{
			await _userRepository.AddUserToClass(uuid, classes[0].Id);
		}

		if (autogeneratePassword || sendInstructions)
		{
			_emailProvider.SendEmail(email, "Access", $"You've been added to {tenantName} as a student. Here's your password: {userPassword}");
		}

		return uuid;
	}

	public async Task<List<string>> AddStudents(string tenantName, string tenantId, TenantType tenantType, List<AddStudentRequestDTO> students)
	{
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);
		await _planEnforcementService.CheckStudentLimitAsync(tenantId, students.Count);

		var studentEmails = students.Select(s => s.Email).ToList();
		var existingStudents = await _userRepository.GetUsersByEmails(studentEmails);

		if (existingStudents.Count > 0)
		{
			throw new UserExistsException();
		}

		foreach (var student in students)
		{
			if (!student.AutogeneratePassword && string.IsNullOrEmpty(student.Password))
			{
				throw new InvalidCredentialsException();
			}
		}

		var uuids = new List<string>();

		foreach (var student in students)
		{
			string userPassword;

			if (student.AutogeneratePassword)
			{
				userPassword = GenerateRandomPassword();
			}
			else
			{
				userPassword = student.Password;
			}

			var uuid = Guid.NewGuid().ToString();
			var hashedPassword = BCrypt.Net.BCrypt.HashPassword(userPassword, 10);

			await _userRepository.CreateUser(uuid, student.Name, student.Email, hashedPassword, UserType.STUDENT, tenantId.ToString(), DateTime.UtcNow, []);
			await _userRepository.SetEmailVerified(uuid, true);

			if(tenantType == TenantType.SINGLE_CLASS && classes.Count > 0)
			{
				await _userRepository.AddUserToClass(uuid, classes[0].Id);
			}

			if (student.AutogeneratePassword || student.SendInstructions)
			{
				_emailProvider.SendEmail(student.Email, "Access", $"You've been added to {tenantName} as a student. Here's your password: {userPassword}");
			}

			uuids.Add(uuid);
		}

		return uuids;
	}

	public async Task AssignClasses(string tenantId, string studentId, IEnumerable<string> classIds)
	{
		var student = await _userRepository.GetUserById(studentId) ?? throw new UserNotFoundException();

		if (student.TenantId != tenantId)
			throw new InvalidTenantException();

		if (student.Type != UserType.STUDENT)
			throw new InvalidUserTypeException();

		var tenantClasses = await _classRepository.GetAllClassesByTenantId(tenantId);
		var tenantClassIds = tenantClasses.Select(c => c.Id).ToList();

		if (classIds.Any(id => !tenantClassIds.Contains(id)))
		{
			throw new InvalidClassException();
		}

		await _userRepository.SetUserClasses(studentId, classIds);
	}

	public async Task UpdateInfo(string tenantId, string studentId, string name, string email)
	{
		var student = await _userRepository.GetUserById(studentId) ?? throw new UserNotFoundException();

		if (student.TenantId != tenantId)
			throw new InvalidTenantException();

		if (student.Type != UserType.STUDENT)
			throw new InvalidUserTypeException();

		var existingStudent = await _userRepository.GetUserByEmail(email);
		if (existingStudent != null && existingStudent.Id != studentId)
		{
			throw new UserExistsException();
		}
		await _userRepository.UpdateUser(studentId, name, email, student.Password, student.Permissions);
	}

	public async Task ResetPassword(string tenantId, string studentId, bool autoGenerate, string password, bool sendInstructions)
	{
		var student = await _userRepository.GetUserById(studentId) ?? throw new UserNotFoundException();

		if (student.TenantId != tenantId)
			throw new InvalidTenantException();

		if (student.Type != UserType.STUDENT)
			throw new InvalidUserTypeException();

		string userPassword;
		if (autoGenerate)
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
		var hashedPassword = BCrypt.Net.BCrypt.HashPassword(userPassword, 10);

		if (autoGenerate || sendInstructions)
		{
			_emailProvider.SendEmail(student.Email, "Password Changed", $"Your password for has changed. Here's your new password: {userPassword}");
		}

		await _userRepository.SetUserPassword(studentId, hashedPassword);

	}

	public async Task DeleteStudent(string tenantId, string studentId)
	{	
		var student = await _userRepository.GetUserById(studentId) ?? throw new UserNotFoundException();
		var classes = await _classRepository.GetAllClassesByTenantId(tenantId);

		if (student.TenantId != tenantId)
			throw new InvalidTenantException();

		if (student.Type != UserType.STUDENT)
		{
			throw new InvalidUserTypeException();
		}

		await _refreshTokenRepository.DeleteTokensByUserId(studentId);
		
		if (student.Tenant!.Type == TenantType.SINGLE_CLASS)
		{
			if (classes.Count > 0)
			{
				await _userRepository.RemoveUserFromClass(studentId, classes[0].Id);
			}
		}
		else if (student.Tenant!.Type == TenantType.ORGANIZATION)
		{
			await _userRepository.SetUserClasses(studentId, []);
		}

		await _userRepository.DeleteUser(studentId);
	}

	public async Task<List<UserClassDTO>> GetStudentClasses(string tenantId, string studentId)
	{
		var student = await _userRepository.GetUserById(studentId) ?? throw new UserNotFoundException();

		if (student.TenantId != tenantId)
			throw new InvalidTenantException();

		if (student.Type != UserType.STUDENT)
			throw new InvalidUserTypeException();

		return student.Classes.Select(c => new UserClassDTO
		{
			Id = c.Id,
			Name = c.Name
		}).ToList();
	}

	public static string GenerateRandomPassword(int length = 12)
	{
		const string chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@#$%^&*";
		var password = new char[length];
		var buffer = new byte[1];
		int maxValidByte = 256 - (256 % chars.Length);

		for (int i = 0; i < length; i++)
		{
			byte b;
			do
			{
				RandomNumberGenerator.Fill(buffer);
				b = buffer[0];
			} while (b >= maxValidByte);

			password[i] = chars[b % chars.Length];
		}

		return new string(password);
	}

}

