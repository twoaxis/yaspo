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
			It.IsAny<string>(), It.IsAny<string>()), Times.AtLeastOnce);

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
			It.IsAny<string>(), It.IsAny<string>()), Times.AtLeastOnce);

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
			It.IsAny<string>(), It.IsAny<string>()), Times.AtLeastOnce);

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

		var mockUser = new User(testUuid, testName, testEmail, testPassword, UserType.STUDENT, testTenantId, DateTime.UtcNow, []);
		mockUser.Tenant = new Domain.Entities.Tenant("1", "test", Domain.Enums.TenantType.SINGLE_CLASS);

		_mockUserRepository.Setup(r => r.GetUserById(testUuid))
			.ReturnsAsync(mockUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("class_id", "class name", testTenantId)
		]);

		await _studentService.DeleteStudent(testTenantId, testUuid);

		_mockUserRepository.Verify(r => r.GetUserById(testUuid), Times.Once);
		_mockRefreshTokenRepository.Verify(r => r.DeleteTokensByUserId(testUuid), Times.Once);
		_mockUserRepository.Verify(r => r.DeleteUser(testUuid), Times.Once);
	}

    [Fact]
    public async Task GetStudent_ShouldThrowExceptionIfUserDoesntExist()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync((User?)null);

        await Assert.ThrowsAsync<UserNotFoundException>(() => _studentService.GetStudent(testTenantId, testUuid));

        _mockUserRepository.Verify(r => r.GetUserById(testUuid), Times.Once);
    }

    [Fact]
    public async Task GetStudent_ShouldThrowExceptionIfTenantMismatch()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";
        string testName = "John Smith";
        string testEmail = "test@example.com";
        string testPassword = "test password";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync(new User(testUuid, testName, testEmail, testPassword, UserType.STUDENT, "wrong tenant id", DateTime.UtcNow, []));

        await Assert.ThrowsAsync<InvalidTenantException>(() => _studentService.GetStudent(testTenantId, testUuid));

        _mockUserRepository.Verify(r => r.GetUserById(testUuid), Times.Once);
    }

    [Fact]
    public async Task GetStudent_ShouldThrowExceptionIfNotStudent()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";
        string testName = "John Smith";
        string testEmail = "test@example.com";
        string testPassword = "test password";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync(new User(testUuid, testName, testEmail, testPassword, UserType.STAFF, testTenantId, DateTime.UtcNow, []));

        await Assert.ThrowsAsync<InvalidUserTypeException>(() => _studentService.GetStudent(testTenantId, testUuid));

        _mockUserRepository.Verify(r => r.GetUserById(testUuid), Times.Once);
    }

    [Fact]
    public async Task GetStudent_Success()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";
        string testName = "John Smith";
        string testEmail = "test@example.com";
        string testPassword = "test password";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync(new User(testUuid, testName, testEmail, testPassword, UserType.STUDENT, testTenantId, DateTime.UtcNow, []));

        var student = await _studentService.GetStudent(testTenantId, testUuid);

        _mockUserRepository.Verify(r => r.GetUserById(testUuid), Times.Once);
        Assert.NotNull(student);
        Assert.Equal(testUuid, student.Id);
    }

    [Fact]
    public async Task UpdateInfo_ShouldThrowExceptionIfUserDoesntExist()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";
        string testName = "New Name";
        string testEmail = "new@example.com";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync((User?)null);

        await Assert.ThrowsAsync<UserNotFoundException>(() => _studentService.UpdateInfo(testTenantId, testUuid, testName, testEmail));

        _mockUserRepository.Verify(r => r.GetUserById(testUuid), Times.Once);
    }

    [Fact]
    public async Task UpdateInfo_ShouldThrowExceptionIfTenantMismatch()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";
        string testName = "New Name";
        string testEmail = "new@example.com";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync(new User(testUuid, "Old Name", "old@example.com", "pass", UserType.STUDENT, "wrong tenant", DateTime.UtcNow, []));

        await Assert.ThrowsAsync<InvalidTenantException>(() => _studentService.UpdateInfo(testTenantId, testUuid, testName, testEmail));
    }

    [Fact]
    public async Task UpdateInfo_ShouldThrowExceptionIfNotStudent()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";
        string testName = "New Name";
        string testEmail = "new@example.com";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync(new User(testUuid, "Old Name", "old@example.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, []));

        await Assert.ThrowsAsync<InvalidUserTypeException>(() => _studentService.UpdateInfo(testTenantId, testUuid, testName, testEmail));
    }

    [Fact]
    public async Task UpdateInfo_ShouldThrowExceptionIfEmailTaken()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";
        string testName = "New Name";
        string testEmail = "taken@example.com";
        string otherUuid = "other";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync(new User(testUuid, "Old Name", "old@example.com", "pass", UserType.STUDENT, testTenantId, DateTime.UtcNow, []));

        _mockUserRepository.Setup(r => r.GetUserByEmail(testEmail))
            .ReturnsAsync(new User(otherUuid, "Other Name", testEmail, "pass", UserType.STUDENT, testTenantId, DateTime.UtcNow, []));

        await Assert.ThrowsAsync<UserExistsException>(() => _studentService.UpdateInfo(testTenantId, testUuid, testName, testEmail));
    }

    [Fact]
    public async Task UpdateInfo_Success()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";
        string testName = "New Name";
        string testEmail = "new@example.com";

        var user = new User(testUuid, "Old Name", "old@example.com", "pass", UserType.STUDENT, testTenantId, DateTime.UtcNow, []);

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync(user);

        _mockUserRepository.Setup(r => r.GetUserByEmail(testEmail))
            .ReturnsAsync((User?)null);

        await _studentService.UpdateInfo(testTenantId, testUuid, testName, testEmail);

        _mockUserRepository.Verify(r => r.UpdateUser(testUuid, testName, testEmail, user.Password, user.Permissions), Times.Once);
    }

    [Fact]
    public async Task ResetPassword_ShouldThrowExceptionIfUserDoesntExist()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync((User?)null);

        await Assert.ThrowsAsync<UserNotFoundException>(() => _studentService.ResetPassword(testTenantId, testUuid, true, "", true));
    }

    [Fact]
    public async Task ResetPassword_ShouldThrowExceptionIfTenantMismatch()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync(new User(testUuid, "name", "email", "pass", UserType.STUDENT, "wrong", DateTime.UtcNow, []));

        await Assert.ThrowsAsync<InvalidTenantException>(() => _studentService.ResetPassword(testTenantId, testUuid, true, "", true));
    }

    [Fact]
    public async Task ResetPassword_ShouldThrowExceptionIfNotStudent()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync(new User(testUuid, "name", "email", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, []));

        await Assert.ThrowsAsync<InvalidUserTypeException>(() => _studentService.ResetPassword(testTenantId, testUuid, true, "", true));
    }

    [Fact]
    public async Task ResetPassword_Success_AutoGenerate()
    {
        string testUuid = "Test Uid";
        string testTenantId = "tenant id";
        string email = "test@example.com";

        var user = new User(testUuid, "name", email, "pass", UserType.STUDENT, testTenantId, DateTime.UtcNow, []);

        _mockUserRepository.Setup(r => r.GetUserById(testUuid))
            .ReturnsAsync(user);

        await _studentService.ResetPassword(testTenantId, testUuid, true, "", true);

        _mockEmailProvider.Verify(p => p.SendEmail(email, "Password Changed", It.IsAny<string>()), Times.Once);
        _mockUserRepository.Verify(r => r.UpdateUser(testUuid, user.Name, user.Email, It.IsAny<string>(), It.IsAny<ICollection<Permission>>()), Times.Once);
    }

	[Fact]
	public async Task GetStudentClasses_Success()
	{
		string testUuid = "user";
		string testTenantId = "tenant";
		var user = new User(testUuid, "name", "email", "pass", UserType.STUDENT, testTenantId, DateTime.UtcNow, []);
		user.Classes.Add(new Class("class1", "Class 1", testTenantId));

		_mockUserRepository.Setup(r => r.GetUserById(testUuid)).ReturnsAsync(user);

		var result = await _studentService.GetStudentClasses(testTenantId, testUuid);

		Assert.Single(result);
		Assert.Equal("class1", result[0].Id);
	}
}
