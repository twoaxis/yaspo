using Application.DTOs.Student;
using Application.DTOs.Staff;
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Moq;

namespace Application.Tests.Services;

public class StaffServiceTests
{

    private readonly Mock<IUserRepository> _mockUserRepository = new();
    private readonly Mock<IEmailProvider> _mockEmailProvider = new();
    private readonly Mock<IRefreshTokenRepository> _mockRefreshTokenRepository = new();
    private readonly Mock<IClassRepository> _mockClassRepository = new();


    private readonly StaffService _staffService;

    public StaffServiceTests()
    {
        _staffService = new StaffService(_mockUserRepository.Object, _mockEmailProvider.Object, _mockRefreshTokenRepository.Object, _mockClassRepository.Object, new Mock<IPlanEnforcementService>().Object);
    }

	[Fact]
	public async Task GetStaffTest()
	{
		string testTenantId = "tenant id";

		var users = new List<User>
		{
			new("id1", "Existing User 1", "test1@example.com", "hashedpassword", UserType.STAFF, null, DateTime.UtcNow, []),
			new("id2", "Existing User 2", "test2@example.com", "hashedpassword", UserType.STAFF, null, DateTime.UtcNow, []),
			new("id3", "Existing User 3", "test3@example.com", "hashedpassword", UserType.STAFF, null, DateTime.UtcNow, []),
		};

		_mockUserRepository.Setup(r => r.GetAllStaffByTenantId(testTenantId)).ReturnsAsync(users);

		var students = await _staffService.GetStaff(testTenantId);

		_mockUserRepository.Verify(r => r.GetAllStaffByTenantId(testTenantId), Times.Once);

		Assert.NotNull(students);
		Assert.IsType<List<StaffDTO>>(students);
		Assert.Equal(3, students.Count);
	}


	[Fact]
    public async Task AddNewStaffTest_ThrowingExceptionWhenUserExists()
    {
        var testName = "John Doe";
        var testEmail = "JohnDoee@gmail.com";
        var testTenantName = "Test Tenant";
        var testTenantId = "tenant-123";
        TenantType testTenantType = TenantType.SINGLE_CLASS;

        var existingUser = new User
        {
            Id = Guid.NewGuid().ToString(),
            Name = testName,
            Email = testEmail,
            Password = "hashedpassword",
            Type = UserType.STAFF,
            TenantId = testTenantId,
			Permissions = new List<Permission>()
		};

        _mockUserRepository.Setup(repo => repo.GetUserByEmail(testEmail))
            .ReturnsAsync(existingUser);

        await Assert.ThrowsAsync<UserExistsException>(async () =>
           await _staffService.AddStaff(testTenantName, testTenantId, testTenantType,
           testName, testEmail, true, "", true, [PermissionType.MANAGE_STAFF.ToString()]));
       

        _mockUserRepository.Verify(repo => repo.GetUserByEmail(testEmail), Times.Once);

    }

    [Fact]

    public async Task AddNewStaffAsync_WithValidData()
    {
        var testName = "Jane Smith";
        var testEmail = "JohnDoee@gmail.com";
        var autogeneratePassword = false;
        var password = "password";
        var sendInstructions = true;

        User expectedstaff = new User
        {
            Id = Guid.NewGuid().ToString(),
            Name = testName,
            Email = testEmail,
            Password = BCrypt.Net.BCrypt.HashPassword(password, 10),
            Type = UserType.STAFF,
            TenantId = "tenant-123",
			Permissions = new List<Permission>()
		};

        _mockUserRepository.Setup(repo => repo.GetUserByEmail(testEmail))
            .ReturnsAsync((User?)null);

        _mockEmailProvider.Setup(emailProvider => emailProvider.SendEmail(
            It.IsAny<string>(),
            It.IsAny<string>(),
            It.IsAny<string>()
        ));
		
		_mockClassRepository.Setup(repo => repo.GetAllClassesByTenantId("tenant-123")).ReturnsAsync([
			new Class("class_id", "class name", "tenant-123")
			]);


		var id = await _staffService.AddStaff("Test Tenant", "tenant-123", TenantType.SINGLE_CLASS, testName, testEmail, autogeneratePassword, password, sendInstructions, ["EDUCATOR"]);

        _mockUserRepository.Verify(repo => repo.GetUserByEmail(testEmail), Times.Once);
        _mockEmailProvider.Verify(emailProvider => emailProvider.SendEmail(
            It.Is<string>(email => email == testEmail),
            It.IsAny<string>(),
            It.Is<string>(body => body.Contains(password))
        ), Times.Once);

		Assert.NotNull(id);
		Assert.IsType<string>(id);

	}

    [Fact]
    public async Task AddNewStaffTest_ThrowingInvalidExceptionWhenPasswordNullAndNoAutogenrated()
    {
        var testName = "John Doe";
        var testEmail = "JohnDoee@gmail.com";
        var testTenantName = "Test Tenant";
        var testTenantId = "tenant-123";
        TenantType testTenantType = TenantType.SINGLE_CLASS;

        _mockUserRepository.Setup(repo => repo.GetUserByEmail(testEmail))
            .ReturnsAsync((User?)null);

        await Assert.ThrowsAsync<InvalidCredentialsException>(async () =>
            await _staffService.AddStaff(testTenantName, testTenantId, testTenantType,
            testName, testEmail, false, null!, true, []));

        _mockUserRepository.Verify(repo => repo.GetUserByEmail(testEmail), Times.Once);

    }

    [Fact]

    public async Task UpdateStaffInfo_ThrowingExceptionWhenUserNotFound()
    {
        var updatedName = "John Doe";
        var testEmail = "JohnDoee@gmail.com";
        var staffId = "staff123";
        var testTenantId = "tenant-123";

        _mockUserRepository.Setup(repo => repo.GetUserById(staffId)) .ReturnsAsync((User?)null);

        await Assert.ThrowsAsync<UserNotFoundException>(async () =>
        await _staffService.UpdateStaffInfo(staffId, testTenantId, updatedName, testEmail, [PermissionType.MANAGE_STAFF.ToString()])
        );

        _mockUserRepository.Verify(repo => repo.GetUserById(staffId), Times.Once);

    }

    [Fact]
    public async Task UpdateStaffInfo_OnUpdatingNameAndPermisions()
    {
        string newName = "John Smith Updated";
        string email = "";
        var permissions = new List<string> { "MANAGE_STAFF" };

        User existingStaff = new User
        {
            Id = "staff123",
            Name = "John Smith",
            Email = "JohnSmith@gmail.com",
            Password = "oldhashedpassword",
            Type = UserType.STAFF,
            TenantId = "tenant-123",
            Permissions = new List<Permission>(),
            Tenant = new Tenant("tenant-123", "Test Tenant", TenantType.SINGLE_CLASS)
        };

        _mockUserRepository.Setup(repo => repo.GetUserById(existingStaff.Id)).ReturnsAsync(existingStaff);

        _mockUserRepository.Setup(repo => repo.UpdateUser(
            existingStaff.Id,
            newName,
            existingStaff.Email,
            existingStaff.Password,
            It.Is<ICollection<Permission>>(perms => perms.Count == 1 && perms.First().Type == PermissionType.MANAGE_STAFF)
        )).Returns(Task.CompletedTask);

        await _staffService.UpdateStaffInfo(existingStaff.Id, existingStaff.TenantId!, newName, email, permissions);
        _mockUserRepository.Verify(repo => repo.GetUserById(existingStaff.Id), Times.Once);
        _mockUserRepository.Verify(repo => repo.UpdateUser(
            existingStaff.Id,
            newName,
            existingStaff.Email,
            existingStaff.Password,
            It.Is<ICollection<Permission>>(perms => perms.Count == 1 && perms.First().Type == PermissionType.MANAGE_STAFF)
        ), Times.Once);
  
        _mockEmailProvider.Verify(emailProvider => emailProvider.SendEmail(
            It.IsAny<string>(),
            It.IsAny<string>(),
            It.IsAny<string>()
        ), Times.Never);
    }

    [Fact]

    public async Task UpdateStaffInfo_ThrowingExceptionForInvalidPermissions()
    {
        string newName = "John Smith Updated";
        string email = "";
        var permissions = new List<string> { "MANAGE_STAFF" , "MANAGE_SELF_PROFILLE" };

        User existingStaff = new User
        {
            Id = "staff123",
            Name = "John Smith",
            Email = "JohnSmith@gmail.com",
            Password = "oldhashedpassword",
            Type = UserType.STAFF,
            TenantId = "tenant-123",
            Permissions = new List<Permission>(),
            Tenant = new Tenant("tenant-123", "Test Tenant", TenantType.SINGLE_CLASS)
        };

        _mockUserRepository.Setup(repo => repo.GetUserById(existingStaff.Id)).ReturnsAsync(existingStaff);

        _mockUserRepository.Setup(repo => repo.UpdateUser(
            existingStaff.Id,
            newName,
            existingStaff.Email,
            existingStaff.Password,
            It.Is<ICollection<Permission>>(perms => perms.Count == 2)
        )).Returns(Task.CompletedTask);

        await Assert.ThrowsAsync<InvalidPermissionException>(async () =>
        await _staffService.UpdateStaffInfo(existingStaff.Id, existingStaff.TenantId!, newName, email, permissions)
        );

        _mockUserRepository.Verify(repo => repo.GetUserById(existingStaff.Id), Times.Once);

        _mockUserRepository.Verify(repo => repo.UpdateUser(
            existingStaff.Id,
            newName,
            existingStaff.Email,
            existingStaff.Password,
            It.Is<ICollection<Permission>>(perms => perms.Count == 2)
        ), Times.Never);

       

    }

    [Fact]

    public async Task ResetStaffPassword_WithRegeneratePassword_SendsPasswordEmail()
    {
        bool regeneratePassword = true;
        string password = "";
        string tenantName = "Test Tenant";

        string? capturedNewPassword = null;
        string? capturedEmailSubject = null;
        string? capturedEmailBody = null;

        User existingStaff = new User
        {
            Id = "staff123",
            Name = "John Smith",
            Email = "JohnSmith@gmail.com",
            Password = "oldhashedpassword",
            Type = UserType.STAFF,
            TenantId = "tenant-123",
            Permissions = new List<Permission>()
        };

        _mockUserRepository.Setup(repo => repo.GetUserById(existingStaff.Id)).ReturnsAsync(existingStaff);

        _mockUserRepository.Setup(r => r.SetUserPassword(
           existingStaff.Id,
           It.Is<string>(p => p != existingStaff.Password)
        )).Callback<string, string>(
        (id, password) =>
        {
            capturedNewPassword = password;
        }
        ).Returns(Task.CompletedTask);

        _mockEmailProvider.Setup(emailProvider => emailProvider.SendEmail(
            It.IsAny<string>(),
            It.IsAny<string>(),
            It.IsAny<string>()
        )).Callback<string, string, string>(
            (to, subject, body) =>
            {
                capturedEmailSubject = subject;
                capturedEmailBody = body;
            }
        );

        await _staffService.ResetStaffPassword(existingStaff.Id, existingStaff.TenantId!, tenantName, regeneratePassword, password, false);
        _mockUserRepository.Verify(repo => repo.GetUserById(existingStaff.Id), Times.Once);
        _mockUserRepository.Verify(repo => repo.SetUserPassword(existingStaff.Id, It.IsAny<string>()), Times.Once);

        _mockEmailProvider.Verify(emailProvider => emailProvider.SendEmail(
            It.Is<string>(e => e == existingStaff.Email),
            "Password Changed",
            It.Is<string>(body => body.Contains("new password"))
        ), Times.Once);

        Assert.NotEqual(existingStaff.Password, capturedNewPassword);
        Assert.NotNull(capturedNewPassword);
    }

    [Fact]

    public async Task ResetStaffPassword_WithCustomPassword_UpdatesAndSendsEmail()
    {
        string tenantName = "Test Tenant";
        var regeneratePassword = false;
        var password = "NewCustomPassword123!";
        var sendInstructions = true;

        User existingStaff = new User
        {
            Id = "staff123",
            Name = "John Smith",
            Email = "JohnSmith@gmail.com",
            Password = "oldhashedpassword",
            Type = UserType.STAFF,
            TenantId = "tenant-123",
            Permissions = new List<Permission>()
        };

        string? hashedPassword = null;

        _mockUserRepository.Setup(repo => repo.GetUserById(existingStaff.Id)).ReturnsAsync(existingStaff);

        _mockUserRepository.Setup(r => r.SetUserPassword(
           existingStaff.Id,
           It.Is<string>(p => p != existingStaff.Password)
        )).Callback<string, string>(
            (id, password) =>
        {
            hashedPassword = password;
        }
        ).Returns(Task.CompletedTask);

        _mockEmailProvider.Setup(emailProvider => emailProvider.SendEmail(
            It.IsAny<string>(),
            It.IsAny<string>(),
            It.IsAny<string>()
        ));

        await _staffService.ResetStaffPassword(existingStaff.Id, existingStaff.TenantId!, tenantName, regeneratePassword, password, sendInstructions);

        _mockUserRepository.Verify(repo => repo.GetUserById(existingStaff.Id), Times.Once);
        _mockUserRepository.Verify(repo => repo.SetUserPassword(existingStaff.Id, It.IsAny<string>()), Times.Once);
        _mockEmailProvider.Verify(emailProvider => emailProvider.SendEmail(
            It.Is<string>(e => e == existingStaff.Email),
            "Password Changed",
            It.Is<string>(body => body.Contains(password))
        ), Times.Once);

        Assert.NotNull(hashedPassword);
        Assert.NotEqual(existingStaff.Password, hashedPassword);
        Assert.True(BCrypt.Net.BCrypt.Verify(password, hashedPassword!));

    }

    [Fact]

    public async Task UpdateStaffInfo_WithNewEmail_UpdatesAndDoesNotSendEmailNotification()
    {
        string newName = "";
        string newEmail = "john.new@example.com";
        var permissions = new List<string>();

        User existingStaff = new User
        {
            Id = "staff123",
            Name = "John Smith",
            Email = "JohnSmith@gmail.com",
            Password = "oldhashedpassword",
            Type = UserType.STAFF,
            TenantId = "tenant-123",
            Permissions = new List<Permission>()
        };
        string? capturedEmail =null;

        _mockUserRepository.Setup(repo => repo.GetUserById(existingStaff.Id)).ReturnsAsync(existingStaff);

        _mockUserRepository.Setup(r => r.UpdateUser(
           existingStaff.Id,
           existingStaff.Name,
           newEmail,
           existingStaff.Password,
           It.IsAny<ICollection<Permission>>()
        )).Callback<string, string, string, string, ICollection<Permission>>(

            (id, name, email, password, perms) =>
            {
                capturedEmail = email;
            }
        ).Returns(Task.CompletedTask);


        await _staffService.UpdateStaffInfo(existingStaff.Id, existingStaff.TenantId!, newName, newEmail, permissions);
        _mockUserRepository.Verify(repo => repo.GetUserById(existingStaff.Id), Times.Once);
        _mockUserRepository.Verify(repo => repo.UpdateUser(
           existingStaff.Id,
           existingStaff.Name,
           newEmail,
           existingStaff.Password,
           It.IsAny<ICollection<Permission>>()
        ), Times.Once);

        _mockEmailProvider.Verify(emailProvider => emailProvider.SendEmail(
            It.IsAny<string>(),
            It.IsAny<string>(),
            It.IsAny<string>()
        ), Times.Never);

        Assert.Equal(newEmail, capturedEmail);
        Assert.NotEqual(existingStaff.Email, capturedEmail);

    }

    [Fact]

    public async Task DeleteStaff_ThrowingExceptionWhenUserNotFound()
    {
        var staffId = "staff123";
        var testTenantId = "tenant-123";

        _mockUserRepository.Setup(repo => repo.GetUserById(staffId)).ReturnsAsync((User?)null);

        await Assert.ThrowsAsync<UserNotFoundException>(async () =>
        await _staffService.DeleteStaff(staffId, testTenantId)
        );
        _mockUserRepository.Verify(repo => repo.GetUserById(staffId), Times.Once);
    }

    [Fact]

    public async Task DeleteStaff_ThrowingExceptionForInvalidTenantId()
    {
        var staffId = "staff123";
        var testTenantId = "tenant-123";
       
        _mockUserRepository.Setup(repo => repo.GetUserById(staffId)).ReturnsAsync(new User
        {
            Id = staffId,
            TenantId = "different-tenant",
            Type = UserType.STAFF
        });

        await Assert.ThrowsAsync<InvalidTenantException>(async () =>
        await _staffService.DeleteStaff(staffId, testTenantId)
        );

        _mockUserRepository.Verify(repo => repo.GetUserById(staffId), Times.Once);



    }

    [Fact]
    public async Task DeleteStaff_ThrowingExceptionForInvalidTenantType()
    {
        var staffId = "staff123";
        var testTenantId = "tenant-123";

        _mockUserRepository.Setup(repo => repo.GetUserById(staffId)).ReturnsAsync(new User
        {
            Id = staffId,
            TenantId = testTenantId,
            Type = UserType.STUDENT
        });
        await Assert.ThrowsAsync<InvalidUserTypeException>(async () =>
        await _staffService.DeleteStaff(staffId, testTenantId)
        );
        _mockUserRepository.Verify(repo => repo.GetUserById(staffId), Times.Once);
    }

    [Fact]

    public async Task DeleteStaff_Success()
    {
        var staffId = "staff123";
        var testTenantId = "tenant-123";
        _mockUserRepository.Setup(repo => repo.GetUserById(staffId)).ReturnsAsync(new User
        {
            Id = staffId,
            TenantId = testTenantId,
            Type = UserType.STAFF,
            Tenant = new Domain.Entities.Tenant("tenant-123", "test", Domain.Enums.TenantType.SINGLE_CLASS)
        });
		_mockClassRepository.Setup(repo => repo.GetAllClassesByTenantId("tenant-123")).ReturnsAsync([
			new Class("class_id", "class name", "tenant-123")
			]);
		_mockUserRepository.Setup(repo => repo.DeleteUser(staffId)).Returns(Task.CompletedTask);
        _mockRefreshTokenRepository.Setup(repo => repo.DeleteTokensByUserId(staffId)).Returns(Task.CompletedTask);
        await _staffService.DeleteStaff(staffId, testTenantId);
        _mockUserRepository.Verify(repo => repo.GetUserById(staffId), Times.Once);
        _mockUserRepository.Verify(repo => repo.DeleteUser(staffId), Times.Once);
        _mockRefreshTokenRepository.Verify(repo => repo.DeleteTokensByUserId(staffId), Times.Once);
    }

	[Fact]
	public async Task GetStaffClasses_Success()
	{
		string testUuid = "user";
		string testTenantId = "tenant";
		var user = new User(testUuid, "name", "email", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, []);
		user.Permissions.Add(new Permission { Type = PermissionType.EDUCATOR, UserId = testUuid });
		user.Classes.Add(new Class("class1", "Class 1", testTenantId));

		_mockUserRepository.Setup(r => r.GetUserById(testUuid)).ReturnsAsync(user);

		var result = await _staffService.GetStaffClasses(testTenantId, testUuid);

		Assert.Single(result);
		Assert.Equal("class1", result[0].Id);
	}

	[Fact]
	public async Task GetStaffClasses_ShouldThrowIfNoEducatorPermission()
	{
		string testUuid = "user";
		string testTenantId = "tenant";
		var user = new User(testUuid, "name", "email", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, []);

		_mockUserRepository.Setup(r => r.GetUserById(testUuid)).ReturnsAsync(user);

		await Assert.ThrowsAsync<InvalidPermissionException>(() => _staffService.GetStaffClasses(testTenantId, testUuid));
	}
}
