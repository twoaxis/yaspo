using Application.DTOs.Student;
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Moq;

namespace Application.Tests.Services;

public class GradeSheetServiceTests
{
	private readonly Mock<IGradeSheetRepository> _mockGradeSheetRepository = new();
	private readonly Mock<IClassRepository> _mockClassRepository = new();

	private readonly GradeSheetService _gradeSheetService;

	public GradeSheetServiceTests()
	{
		_gradeSheetService = new GradeSheetService(
			_mockGradeSheetRepository.Object,
			_mockClassRepository.Object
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

		var sheets = await _gradeSheetService.GetSingleClassGradeSheets(testTenantId);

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

		var uuid = await _gradeSheetService.CreateSingleClassGradeSheet(testName, testTenantId, true);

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

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.DeleteSingleClassGradeSheet(testId, testTenantId));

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

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.DeleteSingleClassGradeSheet(testId, testTenantId));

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

		await _gradeSheetService.DeleteSingleClassGradeSheet(testId, testTenantId);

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

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => _gradeSheetService.SetSingleClassGradeSheetVisibility(testId, testTenantId, true));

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

		await Assert.ThrowsAsync<InvalidTenantException>(() => _gradeSheetService.SetSingleClassGradeSheetVisibility(testId, testTenantId, true));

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

		await _gradeSheetService.SetSingleClassGradeSheetVisibility(testId, testTenantId, true);

		_mockGradeSheetRepository.Verify(r => r.SetGradeSheetVisibility(
			testId,
			true
			), Times.Once);

	}

}
