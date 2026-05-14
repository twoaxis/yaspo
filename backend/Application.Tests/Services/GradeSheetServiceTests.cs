using Application.DTOs.GradeSheets;
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Application.DTOs.Tenant;
using Domain.Interfaces;
using Moq;
using Xunit.Sdk;

namespace Application.Tests.Services;

public class GradeSheetServiceTests
{
	private readonly Mock<IGradeSheetRepository> _mockGradeSheetRepository = new();
	private readonly Mock<IUserRepository> _mockUserRepository = new();
	private readonly Mock<IClassRepository> _mockClassRepository = new();
	private readonly Mock<IFcmTokenRepository> _mockFcmTokenRepository = new();
	private readonly Mock<INotificationProvider> _mockNotificationProvider = new();

	private readonly GradeSheetService _gradeSheetService;

	public GradeSheetServiceTests()
	{
		_gradeSheetService = new GradeSheetService(
			_mockGradeSheetRepository.Object,
			_mockUserRepository.Object,
			_mockClassRepository.Object,
			_mockFcmTokenRepository.Object,
			_mockNotificationProvider.Object
		);
	}

	[Fact]
	public async Task GetGradeSheetsTest()
	{
		string testTenantId = "tenant id";
		string testClassId = "class id";
		string testClassName = "Test class name";
		string userId = "test id";

		var gradeSheets = new List<GradeSheet>
		{
			new("test id 1", "Sheet 1", true, testClassId, DateTime.UtcNow, []),
			new("test id 2", "Sheet 2", true, testClassId, DateTime.UtcNow, []),
			new("test id 3", "Sheet 3", true, testClassId, DateTime.UtcNow, []),
		};

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheetsByClassId(testClassId)).ReturnsAsync(gradeSheets);

		var sheets = await _gradeSheetService.GetGradeSheets(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", UserType.STAFF, userId);

		_mockGradeSheetRepository.Verify(r => r.GetGradeSheetsByClassId(testClassId), Times.Once);

		Assert.NotNull(sheets);
		Assert.IsType<List<GradeSheetDTO>>(sheets);
		Assert.Equal(3, sheets.Count);
	}

	[Fact]
	public async Task CreateGradeSheet_Success()
	{
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		var uuid = await _gradeSheetService.CreateGradeSheet(testName, new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", true, userId);

		_mockGradeSheetRepository.Verify(r => r.CreateGradeSheet(
			It.IsAny<string>(),
			testName,
			testClassId,
			true
			), Times.Once);

		Assert.NotNull(uuid);
		Assert.IsType<string>(uuid);
	}

	[Fact]
	public async Task DeleteGradeSheet_ShouldThrowExceptionWhenNotFound()
	{
		string testId = "Test sheet id";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync((GradeSheet?)null);

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.DeleteGradeSheet(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, userId));

	}
	[Fact]
	public async Task DeleteGradeSheet_ShouldThrowExceptionWhenInvalidClass()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class("wrong class id", testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("wrong class id", testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.DeleteGradeSheet(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, userId));

	}
	[Fact]
	public async Task DeleteGradeSheet_Success()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await _gradeSheetService.DeleteGradeSheet(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, userId);

		_mockGradeSheetRepository.Verify(r => r.DeleteGradeSheet(
			testId
			), Times.Once);

	}

	[Fact]
	public async Task SetGradeSheetVisibility_ShouldThrowExceptionWhenNotFound()
	{
		string testId = "Test sheet id";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync((GradeSheet?)null);

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.SetGradeSheetVisibility(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, true, userId));

	}
	[Fact]
	public async Task SetGradeSheetVisibility_ShouldThrowExceptionWhenInvalidClass()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class("wrong class id", testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("wrong class id", testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.SetGradeSheetVisibility(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, true, userId));

	}
	[Fact]
	public async Task SetGradeSheetVisibility_Success()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await _gradeSheetService.SetGradeSheetVisibility(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, true, userId);

		_mockGradeSheetRepository.Verify(r => r.SetGradeSheetVisibility(
			testId,
			true
			), Times.Once);

	}

	[Fact]
	public async Task AddStudentGrade_Success()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testEmail = "Test@twoaxis.org";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockUserRepository.Setup(r => r.GetUserById(testStudentId))
			.ReturnsAsync(new User("id", "Existing User", testEmail, "hashedpassword", UserType.STUDENT, testTenantId, DateTime.UtcNow, []));

		var uuid = await _gradeSheetService.AddStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade, userId);

		_mockGradeSheetRepository.Verify(r => r.AddStudentRecord(
			It.IsAny<String>(),
			testId,
			testStudentId,
			testGrade
			), Times.Once);

		Assert.NotNull(uuid);
		Assert.IsType<string>(uuid);
	}
	[Fact]
	public async Task AddStudentGrade_ShouldThrowExceptionWhenGradeSheetNotFound()
	{
		string testId = "Test sheet id";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync((GradeSheet?)null);

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.AddStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade, userId));

	}
	[Fact]
	public async Task AddStudentGrade_ShouldThrowExceptionWhenInvalidClass()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class("wrong class id", testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("wrong class id", testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.AddStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade, userId));
	}
	[Fact]
	public async Task AddStudentGrade_ShouldThrowExceptionWhenStudentNotFound()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockUserRepository.Setup(r => r.GetUserById(testStudentId))
			.ReturnsAsync((User?) null);

		await Assert.ThrowsAsync<UserNotFoundException>(() => _gradeSheetService.AddStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade, userId));
	}
	[Fact]
	public async Task AddStudentGrade_ShouldThrowExceptionWhenStudentWrongTenant()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string testEmail = "Test@twoaxis.org";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockUserRepository.Setup(r => r.GetUserById(testStudentId))
			.ReturnsAsync(new User("id", "Existing User", testEmail, "hashedpassword", UserType.STUDENT, "wrongTenantId", DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.AddStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade, userId));
	}
	[Fact]
	public async Task AddStudentGrade_ShouldThrowExceptionWhenStudentWrongType()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string testEmail = "Test@twoaxis.org";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockUserRepository.Setup(r => r.GetUserById(testStudentId))
			.ReturnsAsync(new User("id", "Existing User", testEmail, "hashedpassword", UserType.STAFF, testTenantId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidUserTypeException>(() => _gradeSheetService.AddStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade, userId));
	}

	[Fact]
	public async Task DeleteStudentRecord_Success()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testRecordId = "Test record Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockGradeSheetRepository.Setup(r => r.GetStudentRecordByRecordId(testRecordId)).ReturnsAsync(
			new GradeRecord(testRecordId, testId, testStudentId, "test"));

		await _gradeSheetService.DeleteStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, userId);

		_mockGradeSheetRepository.Verify(r => r.DeleteStudentRecord(
			testRecordId
			), Times.Once);

	}
	[Fact]
	public async Task DeleteStudentRecord_ShouldThrowExceptionWhenGradeSheetNotFound()
	{
		string testId = "Test sheet id";
		string testClassId = "Test class Id";
		string testRecordId = "Test record Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync((GradeSheet?)null);

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.DeleteStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, userId));

	}
	[Fact]
	public async Task DeleteStudentRecord_ShouldThrowExceptionWhenInvalidClass()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testRecordId = "Test record Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class("wrong class id", testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("wrong class id", testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.DeleteStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, userId));
	}
	[Fact]
	public async Task DeleteStudentRecord_ShouldThrowExceptionWhenRecordNotFound()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testRecordId = "Test record Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockGradeSheetRepository.Setup(r => r.GetStudentRecordByRecordId(testRecordId)).ReturnsAsync(
			(GradeRecord?) null);

		await Assert.ThrowsAsync<GradeRecordNotFoundException>(() => _gradeSheetService.DeleteStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, userId));
	}

	[Fact]
	public async Task UpdateStudentRecord_Success()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testRecordId = "Test record Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockGradeSheetRepository.Setup(r => r.GetStudentRecordByRecordId(testRecordId)).ReturnsAsync(
			new GradeRecord(testRecordId, testId, testStudentId, "test"));

		await _gradeSheetService.UpdateStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, testGrade, userId);

		_mockGradeSheetRepository.Verify(r => r.UpdateStudentRecord(
			testRecordId,
			testGrade
			), Times.Once);

	}
	[Fact]
	public async Task UpdateStudentRecord_ShouldThrowExceptionWhenGradeSheetNotFound()
	{
		string testId = "Test sheet id";
		string testClassId = "Test class Id";
		string testRecordId = "Test record Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync((GradeSheet?)null);

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.UpdateStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, testGrade, userId));

	}
	[Fact]
	public async Task UpdateStudentRecord_ShouldThrowExceptionWhenInvalidClass()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testRecordId = "Test record Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class("wrong class id", testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("wrong class id", testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.UpdateStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, testGrade, userId));
	}
	[Fact]
	public async Task UpdateStudentRecord_ShouldThrowExceptionWhenRecordNotFound()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testRecordId = "Test record Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string userId = "user";

		var testUser = new User(userId, "User", "test@test.com", "pass", UserType.STAFF, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockGradeSheetRepository.Setup(r => r.GetStudentRecordByRecordId(testRecordId)).ReturnsAsync(
			(GradeRecord?)null);

		await Assert.ThrowsAsync<GradeRecordNotFoundException>(() => _gradeSheetService.UpdateStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, testGrade, userId));
	}

	[Fact]
	public async Task GetGradeSheetsTest_Student()
	{
		string testTenantId = "tenant id";
		string testClassId = "class id";
		string testClassName = "Test class name";
		string testStudentId = "student id";
		string testGrade = "A";

		var gradeSheets = new List<GradeSheet>
		{
			new("test id 1", "Sheet 1", true, testClassId, DateTime.UtcNow, [
				new GradeRecord("rec1", "test id 1", testStudentId, testGrade)
			])
		};

		var testUser = new User(testStudentId, "Student", "test@test.com", "pass", UserType.STUDENT, testTenantId, DateTime.UtcNow, [])
		{
			Tenant = new Tenant(testTenantId, "Tenant", TenantType.SINGLE_CLASS),
			Classes = new List<Class> { new Class(testClassId, testClassName, testTenantId) }
		};
		_mockUserRepository.Setup(r => r.GetUserById(testStudentId)).ReturnsAsync(testUser);

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetVisibleGradeSheetsWithRecordForStudent(testClassId, testStudentId))
			.ReturnsAsync(gradeSheets);

		var sheets = await _gradeSheetService.GetGradeSheets(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", UserType.STUDENT, testStudentId);

		_mockGradeSheetRepository.Verify(r => r.GetVisibleGradeSheetsWithRecordForStudent(testClassId, testStudentId), Times.Once);

		Assert.NotNull(sheets);
		Assert.Single(sheets);
		Assert.Equal(testGrade, sheets[0].Grade);
	}
}
