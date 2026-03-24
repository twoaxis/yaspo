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

		var gradeSheets = new List<GradeSheet>
		{
			new("test id 1", "Sheet 1", true, testClassId, DateTime.UtcNow, []),
			new("test id 1", "Sheet 1", true, testClassId, DateTime.UtcNow, []),
			new("test id 1", "Sheet 1", true, testClassId, DateTime.UtcNow, []),
		};

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheetsByClassId(testClassId)).ReturnsAsync(gradeSheets);

		var sheets = await _gradeSheetService.GetSingleClassGradeSheets(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", UserType.STAFF, "test id");

		_mockGradeSheetRepository.Verify(r => r.GetGradeSheetsByClassId(testClassId), Times.Once);

		Assert.NotNull(sheets);
		Assert.IsType<List<GradeSheetDTO>>(sheets);
		Assert.Equal(3, sheets.Count);
	}

	[Fact]
	public async Task CreateSingleClassGradeSheet_Success()
	{
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		var uuid = await _gradeSheetService.CreateSingleClassGradeSheet(testName, new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", true);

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
	public async Task DeleteSingleClassGradeSheet_ShouldThrowExceptionWhenNotFound()
	{
		string testId = "Test sheet id";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync((GradeSheet?)null);

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.DeleteSingleClassGradeSheet(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId));

	}
	[Fact]
	public async Task DeleteSingleClassGradeSheet_ShouldThrowExceptionWhenInvalidClass()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("wrong class id", testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.DeleteSingleClassGradeSheet(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId));

	}
	[Fact]
	public async Task DeleteSingleClassGradeSheet_Success()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await _gradeSheetService.DeleteSingleClassGradeSheet(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId);

		_mockGradeSheetRepository.Verify(r => r.DeleteGradeSheet(
			testId
			), Times.Once);

	}

	[Fact]
	public async Task SetSingleClassGradeSheetVisibility_ShouldThrowExceptionWhenNotFound()
	{
		string testId = "Test sheet id";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync((GradeSheet?)null);

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.SetSingleClassGradeSheetVisibility(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, true));

	}
	[Fact]
	public async Task SetSingleClassGradeSheetVisibility_ShouldThrowExceptionWhenInvalidClass()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("wrong class id", testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.SetSingleClassGradeSheetVisibility(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, true));

	}
	[Fact]
	public async Task SetSingleClassGradeSheetVisibility_Success()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await _gradeSheetService.SetSingleClassGradeSheetVisibility(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, true);

		_mockGradeSheetRepository.Verify(r => r.SetGradeSheetVisibility(
			testId,
			true
			), Times.Once);

	}

	[Fact]
	public async Task AddSingleClassStudentGrade_Success()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testEmail = "Test@twoaxis.org";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockUserRepository.Setup(r => r.GetUserById(testStudentId))
			.ReturnsAsync(new User("id", "Existing User", testEmail, "hashedpassword", UserType.STUDENT, testTenantId, DateTime.UtcNow, []));

		var uuid = await _gradeSheetService.AddSingleClassStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade);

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
	public async Task AddSingleClassStudentGrade_ShouldThrowExceptionWhenGradeSheetNotFound()
	{
		string testId = "Test sheet id";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync((GradeSheet?)null);

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.AddSingleClassStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade));

	}
	[Fact]
	public async Task AddSingleClassStudentGrade_ShouldThrowExceptionWhenInvalidClass()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
string testStudentId = "Test student Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("wrong class id", testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.AddSingleClassStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade));
	}
	[Fact]
	public async Task AddSingleClassStudentGrade_ShouldThrowExceptionWhenStudentNotFound()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";


		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockUserRepository.Setup(r => r.GetUserById(testStudentId))
			.ReturnsAsync((User?) null);

		await Assert.ThrowsAsync<UserNotFoundException>(() => _gradeSheetService.AddSingleClassStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade));
	}
	[Fact]
	public async Task AddSingleClassStudentGrade_ShouldThrowExceptionWhenStudentWrongTenant()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string testEmail = "Test@twoaxis.org";


		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockUserRepository.Setup(r => r.GetUserById(testStudentId))
			.ReturnsAsync(new User("id", "Existing User", testEmail, "hashedpassword", UserType.STUDENT, "wrongTenantId", DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.AddSingleClassStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade));
	}
	[Fact]
	public async Task AddSingleClassStudentGrade_ShouldThrowExceptionWhenStudentWrongType()
	{
		string testId = "Test sheet id";
		string testName = "Test sheet name";
		string testClassId = "Test class Id";
		string testStudentId = "Test student Id";
		string testClassName = "Test class name";
		string testTenantId = "Test Tenant Id";
		string testGrade = "test grade";
		string testEmail = "Test@twoaxis.org";

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockUserRepository.Setup(r => r.GetUserById(testStudentId))
			.ReturnsAsync(new User("id", "Existing User", testEmail, "hashedpassword", UserType.STAFF, testTenantId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidUserTypeException>(() => _gradeSheetService.AddSingleClassStudentGrade(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testStudentId, testGrade));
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

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockGradeSheetRepository.Setup(r => r.GetStudentRecordByRecordId(testRecordId)).ReturnsAsync(
			new GradeRecord(testRecordId, testId, testStudentId, "test"));

		await _gradeSheetService.DeleteStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId);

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

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync((GradeSheet?)null);

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.DeleteStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId));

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

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("wrong class id", testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.DeleteStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId));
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

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockGradeSheetRepository.Setup(r => r.GetStudentRecordByRecordId(testRecordId)).ReturnsAsync(
			(GradeRecord?) null);

		await Assert.ThrowsAsync<GradeRecordNotFoundException>(() => _gradeSheetService.DeleteStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId));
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

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockGradeSheetRepository.Setup(r => r.GetStudentRecordByRecordId(testRecordId)).ReturnsAsync(
			new GradeRecord(testRecordId, testId, testStudentId, "test"));

		await _gradeSheetService.UpdateStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, testGrade);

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

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync((GradeSheet?)null);

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.UpdateStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, testGrade));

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

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class("wrong class id", testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.UpdateStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, testGrade));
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

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);
		_mockGradeSheetRepository.Setup(r => r.GetGradeSheet(testId)).ReturnsAsync(
			new GradeSheet(testId, testName, true, testClassId, DateTime.UtcNow, []));

		_mockGradeSheetRepository.Setup(r => r.GetStudentRecordByRecordId(testRecordId)).ReturnsAsync(
			(GradeRecord?)null);

		await Assert.ThrowsAsync<GradeRecordNotFoundException>(() => _gradeSheetService.UpdateStudentRecord(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", testId, testRecordId, testGrade));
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

		_mockClassRepository.Setup(r => r.GetAllClassesByTenantId(testTenantId)).ReturnsAsync([
			new Class(testClassId, testClassName, testTenantId)
		]);

		_mockGradeSheetRepository.Setup(r => r.GetVisibleGradeSheetsWithRecordForStudent(testClassId, testStudentId))
			.ReturnsAsync(gradeSheets);

		var sheets = await _gradeSheetService.GetSingleClassGradeSheets(new TokenTenantDTO { Id = testTenantId, Type = TenantType.SINGLE_CLASS }, "single", UserType.STUDENT, testStudentId);

		_mockGradeSheetRepository.Verify(r => r.GetVisibleGradeSheetsWithRecordForStudent(testClassId, testStudentId), Times.Once);

		Assert.NotNull(sheets);
		Assert.Single(sheets);
		Assert.Equal(testGrade, sheets[0].Grade);
	}
}
