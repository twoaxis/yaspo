using Application.DTOs.User;
using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using Moq;

namespace Application.Tests.Services;

public class UserServiceTests
{
    private readonly Mock<IUserRepository> _mockUserRepository = new();
    private readonly UserService _userService;

    public UserServiceTests()
    {
        _userService = new UserService(_mockUserRepository.Object);
    }

    [Fact]
    public async Task GetUserProfile_ShouldReturnProfile()
    {
        string tenantId = "tenant";
        string userId = "user";
        var user = new User(userId, "Name", "email", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, []);

        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(user);

        var result = await _userService.GetUserProfile(tenantId, userId);

        Assert.Equal("Name", result.Name);
        Assert.Equal("email", result.Email);
    }

    [Fact]
    public async Task GetUserProfile_ShouldThrowIfNotFound()
    {
        string tenantId = "tenant";
        string userId = "user";

        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync((User?)null);

        await Assert.ThrowsAsync<UserNotFoundException>(() => _userService.GetUserProfile(tenantId, userId));
    }

    [Fact]
    public async Task GetUserProfile_ShouldThrowIfTenantMismatch()
    {
        string tenantId = "tenant";
        string userId = "user";
        var user = new User(userId, "Name", "email", "pass", UserType.STAFF, "other", DateTime.UtcNow, []);

        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(user);

        await Assert.ThrowsAsync<InvalidTenantException>(() => _userService.GetUserProfile(tenantId, userId));
    }

    [Fact]
    public async Task UpdateName_ShouldUpdate()
    {
        string userId = "user";
        string name = "New Name";

        await _userService.UpdateName(userId, name);

        _mockUserRepository.Verify(r => r.SetUserName(userId, name), Times.Once);
    }

    [Fact]
    public async Task GetUserClasses_ShouldReturnClasses()
    {
        string tenantId = "tenant";
        string userId = "user";
        var user = new User(userId, "Name", "email", "pass", UserType.STAFF, tenantId, DateTime.UtcNow, []);
        user.Classes.Add(new Class("class1", "Class 1", tenantId));
        user.Classes.Add(new Class("class2", "Class 2", tenantId));

        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(user);

        var result = await _userService.GetUserClasses(userId, tenantId);

        Assert.Equal(2, result.Count);
        Assert.Contains(result, c => c.Id == "class1");
        Assert.Contains(result, c => c.Id == "class2");
    }

    [Fact]
    public async Task GetUserClasses_ShouldThrowIfTenantMismatch()
    {
        string tenantId = "tenant";
        string userId = "user";
        var user = new User(userId, "Name", "email", "pass", UserType.STAFF, "other", DateTime.UtcNow, []);

        _mockUserRepository.Setup(r => r.GetUserById(userId)).ReturnsAsync(user);

        await Assert.ThrowsAsync<InvalidTenantException>(() => _userService.GetUserClasses(userId, tenantId));
    }
}
