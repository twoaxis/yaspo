using Application.Services;
using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;
using Moq;

namespace Application.Tests.Services;

public class GradeSheetServiceTests
{
	private readonly Mock<IGradeSheetRepository> _mockGradeSheetRepository = new();
	private readonly Mock<IClassRepository> _mockClassRepository = new();

	private readonly GradeSheetService gradeSheetService;

	public GradeSheetServiceTests()
	{
		gradeSheetService = new GradeSheetService(
			_mockGradeSheetRepository.Object,
			_mockClassRepository.Object
		);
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

		var uuid = await gradeSheetService.CreateSingleClassGradeSheet(testName, testTenantId, true);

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

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => gradeSheetService.DeleteSingleClassGradeSheet(testId, testTenantId));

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

		await Assert.ThrowsAsync<InvalidTenantException>(() => gradeSheetService.DeleteSingleClassGradeSheet(testId, testTenantId));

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

		await gradeSheetService.DeleteSingleClassGradeSheet(testId, testTenantId);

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

		await Assert.ThrowsAsync<GradeSheetNotFoundException>(() => gradeSheetService.SetSingleClassGradeSheetVisibility(testId, testTenantId, true));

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

		await Assert.ThrowsAsync<InvalidTenantException>(() => gradeSheetService.SetSingleClassGradeSheetVisibility(testId, testTenantId, true));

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

		await gradeSheetService.SetSingleClassGradeSheetVisibility(testId, testTenantId, true);

		_mockGradeSheetRepository.Verify(r => r.SetGradeSheetVisibility(
			testId,
			true
			), Times.Once);

	}

}
