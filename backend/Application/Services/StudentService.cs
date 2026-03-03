using Application.DTOs.Student;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using System;
using System.Security.Cryptography;

namespace Application.Services;

public class StudentService(IUserRepository userRepository, IRefreshTokenRepository refreshTokenRepository, IClassRepository classRepository, IEmailProvider emailProvider, IServiceProvider serviceProvider, ITenantRepository tenantRepository)
{
	private readonly IUserRepository _userRepository = userRepository;
	private readonly IRefreshTokenRepository _refreshTokenRepository = refreshTokenRepository;
	private readonly IClassRepository _classRepository = classRepository;
	private readonly IEmailProvider _emailProvider = emailProvider;
	private readonly IServiceProvider _serviceProvider = serviceProvider;
	private readonly ITenantRepository _tenantRepository = tenantRepository;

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

		if (existingStudent != null)
		{
			throw new UserExistsException();
		}

		var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
		var configuration = _serviceProvider.GetService<IConfiguration>() ?? throw new Exception();

		var planSection = configuration.GetSection("Plans").GetChildren().FirstOrDefault(p => p.Key.StartsWith(tenant.Type.ToString()) && p.GetValue<string>("name") == tenant.Plan);
		if (planSection == null)
			throw new PlanNotFoundException();
		var studentsLimit = planSection.GetSection("limits").GetValue<int>("students");
		var currentStudentsCount = (await _userRepository.GetAllStudentsByTenantId(tenantId)).Count;
		if (currentStudentsCount >= studentsLimit)
		{
			throw new StudentLimitExceededException();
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
		await _userRepository.AddUserToClass(uuid, classes[0].Id);

		if (autogeneratePassword || sendInstructions)
		{
			_emailProvider.SendEmail(email, "Access", $"You've been added to {tenantName} as a student. Here's your password: {userPassword}");
		}

		if(tenantType == TenantType.SINGLE_CLASS)
		{
			await _userRepository.AddUserToClass(uuid, (await _classRepository.GetAllClassesByTenantId(tenantId))[0].Id);
		}
		return uuid;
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

		await _userRepository.UpdateUser(studentId, student.Name, student.Email, hashedPassword, []);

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
		await _userRepository.RemoveUserFromClass(studentId, classes[0].Id);
		await _userRepository.DeleteUser(studentId);
	}


	public static string GenerateRandomPassword(int length = 12)
	{
		const string chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!@#$%^&*";
		var bytes = new byte[length];
		RandomNumberGenerator.Fill(bytes);
		return new string([.. bytes.Select(b => chars[b % chars.Length])]);
	}

}

