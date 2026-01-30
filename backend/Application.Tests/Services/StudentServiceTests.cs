using Application.DTOs.Student;
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Moq;

namespace Application.Tests.Services;

public class StudentServiceTests
{
	private readonly Mock<IUserRepository> _mockUserRepository = new();
	private readonly Mock<IRefreshTokenRepository> _mockRefreshTokenRepository = new();
	private readonly Mock<IClassRepository> _mockClassRepository = new();
	private readonly Mock<IEmailProvider> _mockEmailProvider = new();

	private readonly StudentService _studentService;

	public StudentServiceTests()
	{

		_studentService = new StudentService(
			_mockUserRepository.Object,
			_mockRefreshTokenRepository.Object,
			_mockClassRepository.Object,
			_mockEmailProvider.Object
		);
	}

	[Fact]
	public async Task GetStudentsTest()
	{
		string testTenantId = "tenant id";

		var users = new List<User>
		{
			new("id1", "Existing User 1", "test1@example.com", "hashedpassword", UserType.STUDENT, null, DateTime.UtcNow, []),
			new("id2", "Existing User 2", "test2@example.com", "hashedpassword", UserType.STUDENT, null, DateTime.UtcNow, []),
			new("id3", "Existing User 3", "test3@example.com", "hashedpassword", UserType.STUDENT, null, DateTime.UtcNow, []),
		};

		_mockUserRepository.Setup(r => r.GetAllStudentsByTenantId(testTenantId)).ReturnsAsync(users);

		var students = await _studentService.GetStudents(testTenantId);

		_mockUserRepository.Verify(r => r.GetAllStudentsByTenantId(testTenantId), Times.Once);

		Assert.NotNull(students);
		Assert.IsType<List<StudentDTO>>(students);
		Assert.Equal(3, students.Count);
	}


	[Fact]
	public async Task AddStudentTest_ShouldThrowAnExceptionWhenUserExists()
	{
		string testName = "John Smith";
		string testEmail = "test@example.com";
		string testTenantName = "tenant name";
		string testTenantId = "tenant id";
		TenantType testTenantType = TenantType.SINGLE_CLASS;

		_mockUserRepository.Setup(r => r.GetUserByEmail(testEmail))
			.ReturnsAsync(new User("id", "Existing User", testEmail, "hashedpassword", UserType.STUDENT, null, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<UserExistsException>(() => _studentService.AddStudent(testTenantName, testTenantId, testTenantType, testName, testEmail, true, "", true));

		_mockUserRepository.Verify(r => r.GetUserByEmail(testEmail), Times.Once);
	}

	[Fact]
	public async Task AddStudentTest_ShouldThrowAnExceptionWhenNoPasswordOnNoAutogenerate()
	{
		string testName = "John Smith";
		string testEmail = "test@example.com";
		string testTenantName = "tenant name";
		string testTenantId = "tenant id";

		TenantType testTenantType = TenantType.SINGLE_CLASS;

		_mockUserRepository.Setup(r => r.GetUserByEmail(testEmail))
			.ReturnsAsync((User?)null);

		await Assert.ThrowsAsync<InvalidCredentialsException>(() => _studentService.AddStudent(testTenantName, testTenantId, testTenantType, testName, testEmail, false, "", false));

		_mockUserRepository.Verify(r => r.GetUserByEmail(testEmail), Times.Once);
	}

	[Fact]
	public async Task AddStudentSingleClassTest_SuccessOnCustomPasswordAndEmail()
	{
		string testName = "John Smith";
		string testEmail = "test@example.com";
		string testTenantName = "tenant name";
		string testTenantId = "tenant id";
		string testPassword = "test password";

		TenantType testTenantType = TenantType.SINGLE_CLASS;

		string? capturedHashedPassword = null;

		_mockUserRepository.Setup(r => r.GetUserByEmail(testEmail))
			.ReturnsAsync((User?)null);

		_mockUserRepository.Setup(r => r.CreateUser(

			It.IsAny<string>(),
			testName,
            testEmail,
			It.IsAny<string>(),
			UserType.STUDENT,
			testTenantId,
			It.IsAny<DateTime>(),
			It.IsAny<ICollection<Permission>>()
		)).Callback<string, string, string, string, UserType, string, DateTime, ICollection<Permission>>((id, name, email, hashedPassword, type, tenantId, createdAt, perms) =>
		{
			capturedHashedPassword = hashedPassword;
		});

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
				new Class("test_id", testTenantName, testTenantId),
			]);
		var uuid = await _studentService.AddStudent(testTenantName, testTenantId, testTenantType, testName, testEmail, false, testPassword, true);


		_mockUserRepository.Verify(r => r.GetUserByEmail(testEmail), Times.Once);
		_mockUserRepository.Verify(r => r.CreateUser(
			It.IsAny<string>(),
			testName,
            testEmail,
			It.IsAny<string>(),
			UserType.STUDENT,
			testTenantId,
			It.Is<DateTime>(d => (DateTime.UtcNow - d).TotalSeconds < 5), // Grace period
			It.Is<ICollection<Permission>>(perms =>
				perms.Count == 0
			)),
			Times.Once);


		_mockUserRepository.Verify(r => r.AddUserToClass(
			It.IsAny<string>(), It.IsAny<string>()), Times.Once);

		_mockEmailProvider.Verify(p => p.SendEmail(testEmail, It.IsAny<string>(), It.IsAny<string>()), Times.Once);

		Assert.NotNull(uuid);
		Assert.IsType<string>(uuid);
		Assert.NotNull(capturedHashedPassword);
		Assert.True(BCrypt.Net.BCrypt.Verify(testPassword, capturedHashedPassword));
	}

	[Fact]
	public async Task AddStudentSingleClassTest_SuccessOnCustomPasswordAndNoEmail()
	{
		string testName = "John Smith";
		string testEmail = "test@example.com";
		string testTenantName = "tenant name";
		string testTenantId = "tenant id";
		string testPassword = "test password";

		TenantType testTenantType = TenantType.SINGLE_CLASS;

		string? capturedHashedPassword = null;

		_mockUserRepository.Setup(r => r.GetUserByEmail(testEmail))
			.ReturnsAsync((User?)null);

		_mockUserRepository.Setup(r => r.CreateUser(

			It.IsAny<string>(),
			testName,
            testEmail,
			It.IsAny<string>(),
			UserType.STUDENT,
			testTenantId,
			It.IsAny<DateTime>(),
			It.IsAny<ICollection<Permission>>()
		)).Callback<string, string, string, string, UserType, string, DateTime, ICollection<Permission>>((id, name, email, hashedPassword, type, tenantId, createdAt, perms) =>
		{
			capturedHashedPassword = hashedPassword;
		});

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
				new Class("test_id", testTenantName, testTenantId),
			]);

		var uuid = await _studentService.AddStudent(testTenantName, testTenantId, testTenantType, testName, testEmail, false, testPassword, false);

		_mockUserRepository.Verify(r => r.GetUserByEmail(testEmail), Times.Once);
		_mockUserRepository.Verify(r => r.CreateUser(
			It.IsAny<string>(),
			testName,
            testEmail,
			It.IsAny<string>(),
			UserType.STUDENT,
			testTenantId, 
			It.Is<DateTime>(d => (DateTime.UtcNow - d).TotalSeconds < 5), // Grace period
			It.Is<ICollection<Permission>>(perms =>
				perms.Count == 0
			)),
			Times.Once);

		_mockUserRepository.Verify(r => r.AddUserToClass(
			It.IsAny<string>(), It.IsAny<string>()), Times.Once);

		_mockEmailProvider.Verify(p => p.SendEmail(testEmail, It.IsAny<string>(), It.IsAny<string>()), Times.Never);

		Assert.NotNull(uuid);
		Assert.IsType<string>(uuid);
		Assert.NotNull(capturedHashedPassword);
		Assert.True(BCrypt.Net.BCrypt.Verify(testPassword, capturedHashedPassword));
	}


	[Fact]
	public async Task AddStudentSingleClassTest_SuccessOnAutogenPasswordForcedEmail()
	{
		string testName = "John Smith";
		string testEmail = "test@example.com";
		string testTenantName = "tenant name";
		string testTenantId = "tenant id";
		string testPassword = "test password";

		TenantType testTenantType = TenantType.SINGLE_CLASS;

		_mockUserRepository.Setup(r => r.GetUserByEmail(testEmail))
			.ReturnsAsync((User?)null);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
				new Class("test_id", testTenantName, testTenantId),
			]);

		var uuid = await _studentService.AddStudent(testTenantName, testTenantId, testTenantType, testName, testEmail, true, testPassword, false);

		_mockUserRepository.Verify(r => r.GetUserByEmail(testEmail), Times.Once);
		_mockUserRepository.Verify(r => r.CreateUser(
			It.IsAny<string>(),
			testName,
            testEmail,
			It.Is<string>(password => password != testPassword),
			UserType.STUDENT,
			testTenantId, 
			It.Is<DateTime>(d => (DateTime.UtcNow - d).TotalSeconds < 5), // Grace period
			It.Is<ICollection<Permission>>(perms =>
				perms.Count == 0
			)),
			Times.Once);

		_mockUserRepository.Verify(r => r.AddUserToClass(
			It.IsAny<string>(), It.IsAny<string>()), Times.Once);

		_mockEmailProvider.Verify(p => p.SendEmail(testEmail, It.IsAny<string>(), It.IsAny<string>()), Times.Once);

		Assert.NotNull(uuid);
		Assert.IsType<string>(uuid);
	}

	[Fact]
	public async Task DeleteStudent_ShouldThrowExceptionIfUserDoesntExist()
	{
		string testUuid = "Test Uid";
		string testTenantId = "tenant id";

		_mockUserRepository.Setup(r => r.GetUserById(testUuid))
			.ReturnsAsync((User?)null);

		await Assert.ThrowsAsync<UserNotFoundException>(() => _studentService.DeleteStudent(testTenantId, testUuid));

		_mockUserRepository.Verify(r => r.GetUserById(testUuid), Times.Once);
	}

	[Fact]
	public async Task DeleteStudent_ShouldThrowExceptionIfTenantMismatch()
	{

		string testUuid = "Test Uid";
		string testName = "John Smith";
		string testEmail = "test@example.com";
		string testTenantId = "tenant id";
		string testPassword = "test password";

		_mockUserRepository.Setup(r => r.GetUserById(testUuid))
			.ReturnsAsync(new User(testUuid, testName, testEmail, testPassword, UserType.STUDENT, "wrong tenant id", DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _studentService.DeleteStudent(testTenantId, testUuid));

		_mockUserRepository.Verify(r => r.GetUserById(testUuid), Times.Once);
	}

	[Fact]
	public async Task DeleteStudent_ShouldThrowExceptionIfNotStudent()
	{

		string testUuid = "Test Uid";
		string testName = "John Smith";
        string testEmail = "test@example.com";
		string testTenantId = "tenant id";
		string testPassword = "test password";

		_mockUserRepository.Setup(r => r.GetUserById(testUuid))
			.ReturnsAsync(new User(testUuid, testName,testEmail, testPassword, UserType.STAFF, testTenantId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidUserTypeException>(() => _studentService.DeleteStudent(testTenantId, testUuid));

		_mockUserRepository.Verify(r => r.GetUserById(testUuid), Times.Once);
	}

	[Fact]
	public async Task DeleteStudent_Success()
	{

		string testUuid = "Test Uid";
		string testName = "John Smith";
        string testEmail = "test@example.com";
		string testTenantId = "tenant id";
		string testPassword = "test password";

		_mockUserRepository.Setup(r => r.GetUserById(testUuid))
			.ReturnsAsync(new User(testUuid, testName, testEmail, testPassword, UserType.STUDENT, testTenantId, DateTime.UtcNow, []));

		await _studentService.DeleteStudent(testTenantId, testUuid);

		_mockUserRepository.Verify(r => r.GetUserById(testUuid), Times.Once);
		_mockRefreshTokenRepository.Verify(r => r.DeleteTokensByUserId(testUuid), Times.Once);
		_mockUserRepository.Verify(r => r.DeleteUser(testUuid), Times.Once);
	}

}