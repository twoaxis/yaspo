using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Interfaces;
using Moq;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Application.Tests.Services
{
    public class StaffServiceTests
    {

        private readonly Mock<IUserRepository> _mockUserRepository = new();
        private readonly Mock<IEmailProvider> _mockEmailProvider = new();
        private readonly Mock<IRefreshTokenRepository> _mockRefreshTokenRepository = new();

        private readonly StaffService _staffService;

        public StaffServiceTests()
        {
            _staffService = new StaffService(_mockUserRepository.Object, _mockEmailProvider.Object, _mockRefreshTokenRepository.Object);
        }

        [Fact]


        public async Task AddNewStaffTest_ThrowingExceptionWhenUserExists()
        {
            var testName = "John Doe";
            var testEmail = "JohnDoee@gmail.com";
            var testTenantName = "Test Tenant";
            var testTenantId = "tenant-123";
            TenantType testTenantType = TenantType.SINGLE_CLASS;

            _mockUserRepository.Setup(repo => repo.GetUserByEmail(testEmail))
                .ReturnsAsync((User?)null);

            await _staffService.AddStaff(testTenantName, testTenantId, testTenantType, testName, testEmail, true, "", true);

            _mockUserRepository.Verify(repo => repo.GetUserByEmail(testEmail), Times.Once);

        }



    }
}
