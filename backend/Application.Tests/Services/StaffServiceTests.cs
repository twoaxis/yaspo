using Application.Services;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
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

            var existingUser = new User
            {
                Id = Guid.NewGuid().ToString(),
                Name = testName,
                Email = testEmail,
                Password = "hashedpassword",
                Type = UserType.STAFF,
                TenantId = testTenantId,
                Permissions = []
            };

            _mockUserRepository.Setup(repo => repo.GetUserByEmail(testEmail))
                .ReturnsAsync(existingUser);

            await Assert.ThrowsAsync<UserExistsException>(async () =>
               await _staffService.AddStaff(testTenantName, testTenantId, testTenantType,
               testName, It.IsAny<string>(), testEmail, true, "", true));
           

            _mockUserRepository.Verify(repo => repo.GetUserByEmail(testEmail), Times.Once);

        }

        [Fact]

        public async Task AddNewStaffAsync_WithValidData()
        {
            var testName = "Jane Smith";
            var testTitle = "Manager";
            var testEmail = "JohnDoee@gmail.com";
            var autogeneratePassword = false;
            var password = "password";
            var sendInstructions = true;

            User expectedstaff = new User
            {
                Id = Guid.NewGuid().ToString(),
                Name = testName,
                Title = testTitle,
                Email = testEmail,
                Password = BCrypt.Net.BCrypt.HashPassword(password, 10),
                Type = UserType.STAFF,
                TenantId = "tenant-123",
                Permissions = []

            };

            _mockUserRepository.Setup(repo => repo.GetUserByEmail(testEmail))
                .ReturnsAsync((User?)null);

            _mockEmailProvider.Setup(emailProvider => emailProvider.SendEmail(
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<string>()
            ));

            await _staffService.AddStaff("Test Tenant", "tenant-123", TenantType.SINGLE_CLASS, testName, testTitle,testEmail, autogeneratePassword, password, sendInstructions);

            _mockUserRepository.Verify(repo => repo.GetUserByEmail(testEmail), Times.Once);
            _mockEmailProvider.Verify(emailProvider => emailProvider.SendEmail(
                It.Is<string>(email => email == testEmail),
                It.IsAny<string>(),
                It.Is<string>(body => body.Contains(password))
            ), Times.Once);
           
            

        }


        [Fact]

        public async Task AddNewStaffTest_ThrowingInvalidExceptionWhenPasswordNullAndNoAutogenrated()
        {
            var testName = "John Doe";
            var testTitle = "Manager";
            var testEmail = "JohnDoee@gmail.com";
            var testTenantName = "Test Tenant";
            var testTenantId = "tenant-123";
            TenantType testTenantType = TenantType.SINGLE_CLASS;

            _mockUserRepository.Setup(repo => repo.GetUserByEmail(testEmail))
                .ReturnsAsync((User?)null);

            await Assert.ThrowsAsync<InvalidCredentialsException>(async () =>
                await _staffService.AddStaff(testTenantName, testTenantId, testTenantType,
                testName, testTitle, testEmail, false, null!, true));

            _mockUserRepository.Verify(repo => repo.GetUserByEmail(testEmail), Times.Once);

        }

        [Fact]

        public async Task UpdateStaff_ThrowingExceptionWhenUserNotFound()
        {
            var updatedName = "John Doe";
            var testEmail = "JohnDoee@gmail.com";
            var staffId = "staff123";
            var testTenantName = "Test Tenant";
            var testTenantId = "tenant-123";
            TenantType testTenantType = TenantType.SINGLE_CLASS;

            _mockUserRepository.Setup(repo => repo.GetUserById(staffId)) .ReturnsAsync((User?)null);

            await Assert.ThrowsAsync<UserNotFoundException>(async () =>
            await _staffService.UpdateStaff(staffId, testTenantName, testTenantId, testTenantType, updatedName, It.IsAny<string>(), testEmail,false, "password", [PermissionType.MANAGE_STAFF.ToString()])
            );

            _mockUserRepository.Verify(repo => repo.GetUserById(staffId), Times.Once);

        }

        [Fact]
        public async Task updateStaff_OnUpdatingNameAndPermisions()
        {
            string newName = "John Smith Updated";
            string email = "";
            bool regeneratePassword = false;
            string password = "";
            var permissions = new List<string> { "MANAGE_STAFF" };

            User existingStaff = new User
            {
                Id = "staff123",
                Name = "John Smith",
                Title = "Manager",
                Email = "JohnSmith@gmail.com",
                Password = "oldhashedpassword",
                Type = UserType.STAFF,
                TenantId = "tenant-123",
                Permissions = new List<Permission>()
            };

            _mockUserRepository.Setup(repo => repo.GetUserById(existingStaff.Id)).ReturnsAsync(existingStaff);

            _mockUserRepository.Setup(repo => repo.UpdateUser(
                existingStaff.Id,
                newName,
                It.IsAny<string>(),
                existingStaff.Email,
                existingStaff.Password,
                It.Is<ICollection<Permission>>(perms => perms.Count == 1 && perms.First().Type == PermissionType.MANAGE_STAFF)
            )).Returns(Task.CompletedTask);

            await _staffService.UpdateStaff(existingStaff.Id, "Test Tenant", existingStaff.TenantId!, TenantType.SINGLE_CLASS, newName, It.IsAny<string>(), email, regeneratePassword, password, permissions);
            _mockUserRepository.Verify(repo => repo.GetUserById(existingStaff.Id), Times.Once);
            _mockUserRepository.Verify(repo => repo.UpdateUser(
                existingStaff.Id,
                newName,
                It.IsAny<string>(),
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

        public async Task UpdateStaff_ThrowingExceptionForInvalidPermissions()
        {
            string newName = "John Smith Updated";
            string email = "";
            bool regeneratePassword = false;
            string password = "";
            var permissions = new List<string> { "MANAGE_STAFF" , "MANAGE_SELF_PROFILLE" };

            User existingStaff = new User
            {
                Id = "staff123",
                Name = "John Smith",
                Title = "Manager",
                Email = "JohnSmith@gmail.com",
                Password = "oldhashedpassword",
                Type = UserType.STAFF,
                TenantId = "tenant-123",
                Permissions = new List<Permission>()
            };

            _mockUserRepository.Setup(repo => repo.GetUserById(existingStaff.Id)).ReturnsAsync(existingStaff);

            _mockUserRepository.Setup(repo => repo.UpdateUser(
                existingStaff.Id,
                newName,
                It.IsAny<string>(),
                existingStaff.Email,
                existingStaff.Password,
                It.Is<ICollection<Permission>>(perms => perms.Count == 2)
            )).Returns(Task.CompletedTask);

            await Assert.ThrowsAsync<InvalidPermissionException>(async () =>
            await _staffService.UpdateStaff(existingStaff.Id, "Test Tenant", existingStaff.TenantId!, TenantType.SINGLE_CLASS, newName, It.IsAny<string>(), email, regeneratePassword, password, permissions)
            );

            _mockUserRepository.Verify(repo => repo.GetUserById(existingStaff.Id), Times.Once);

            _mockUserRepository.Verify(repo => repo.UpdateUser(
                existingStaff.Id,
                newName,
                It.IsAny<string>(),
                existingStaff.Email,
                existingStaff.Password,
                It.Is<ICollection<Permission>>(perms => perms.Count == 2)
            ), Times.Never);

           

        }

        [Fact]

        public async Task UpdateStaff_WithRegeneratePassword_SendsPasswordEmail()
        {
            string newName = "";
            var NewTitle = "";
            string email = ""; 
            bool regeneratePassword = true;
            string password = "";
            var permissions = new List<string> {};

            string? capturedNewPassword = null;
            string? capturedEmailSubject = null;
            string? capturedEmailBody = null;

            User existingStaff = new User
            {
                Id = "staff123",
                Name = "John Smith",
                Title ="Manager",
                Email = "JohnSmith@gmail.com",
                Password = "oldhashedpassword",
                Type = UserType.STAFF,
                TenantId = "tenant-123",
                Permissions = new List<Permission>()
            };

            _mockUserRepository.Setup(repo => repo.GetUserById(existingStaff.Id)).ReturnsAsync(existingStaff);

            _mockUserRepository.Setup(r => r.UpdateUser(
               existingStaff.Id,
               existingStaff.Name,
               existingStaff.Title,
               existingStaff.Email,
               It.Is<string>(p => p != existingStaff.Password),
               It.IsAny<ICollection<Permission>>()
            )).Callback<string, string,string, string, string, ICollection<Permission>>(
            (id, name,title, email, password, perms) =>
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

            await _staffService.UpdateStaff(existingStaff.Id, "Test Tenant", existingStaff.TenantId!, TenantType.SINGLE_CLASS, newName,NewTitle, email, regeneratePassword, password, permissions);
            _mockUserRepository.Verify(repo => repo.GetUserById(existingStaff.Id), Times.Once);

            _mockEmailProvider.Verify(emailProvider => emailProvider.SendEmail(
                It.Is<string>(e => e == existingStaff.Email),
                "Password Changed",
                It.Is<string>(body => body.Contains("new password"))
            ), Times.Once);

            Assert.NotEqual(existingStaff.Password, capturedNewPassword);
            Assert.NotNull(capturedNewPassword);
        }

        [Fact]

        public async Task UpdateStaff_WithCustomPassword_UpdatesAndSendsEmail()
        {
            var newName = "John Smith";
            var email = "";
            var title = "";
            var regeneratePassword = false;
            var password = "NewCustomPassword123!";
            var permissions = new List<string> { "MANAGE_STAFF" };

            User existingStaff = new User
            {
                Id = "staff123",
                Name = "John Smith",
                Title = "Manager",
                Email = "JohnSmith@gmail.com",
                Password = "oldhashedpassword",
                Type = UserType.STAFF,
                TenantId = "tenant-123",
                Permissions = new List<Permission>()
            };

            string? hashedPassword = null;

            _mockUserRepository.Setup(repo => repo.GetUserById(existingStaff.Id)).ReturnsAsync(existingStaff);

            _mockUserRepository.Setup(r => r.UpdateUser(
               existingStaff.Id,
               newName,
               existingStaff.Title,
               existingStaff.Email,
               It.Is<string>(p => p != existingStaff.Password),
               It.IsAny<ICollection<Permission>>()
            )).Callback<string, string,string, string, string, ICollection<Permission>>(
                (id, name,title ,email, password, perms) =>
            {
                hashedPassword = password;
            }
            ).Returns(Task.CompletedTask);

            _mockEmailProvider.Setup(emailProvider => emailProvider.SendEmail(
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<string>()
            ));

            await _staffService.UpdateStaff(existingStaff.Id, "Test Tenant", existingStaff.TenantId!, TenantType.SINGLE_CLASS, newName, title,email, regeneratePassword, password, permissions);

            _mockUserRepository.Verify(repo => repo.GetUserById(existingStaff.Id), Times.Once);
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

        public async Task UpdateStaff_WithNewEmail_UpdatesAndSendsEmailNotification()
        {
            string newName = "";
            string newTitle = "";
            string newEmail = "john.new@example.com";
            bool regeneratePassword = false;
            string password = "";
            var permissions = new List<string>();

            User existingStaff = new User
            {
                Id = "staff123",
                Name = "John Smith",
                Title = "Manager",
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
               existingStaff.Title,
               newEmail,
               existingStaff.Password,
               It.IsAny<ICollection<Permission>>()
            )).Callback<string, string,string ,string, string, ICollection<Permission>>(

                (id, name,title,email, password, perms) =>
                {
                    capturedEmail = email;
                }
            ).Returns(Task.CompletedTask);


            await _staffService.UpdateStaff(existingStaff.Id, "Test Tenant", existingStaff.TenantId!, TenantType.SINGLE_CLASS, newName,newTitle ,newEmail, regeneratePassword, password, permissions);
            _mockUserRepository.Verify(repo => repo.GetUserById(existingStaff.Id), Times.Once);
            _mockUserRepository.Verify(repo => repo.UpdateUser(
               existingStaff.Id,
               existingStaff.Name,
               existingStaff.Title,
               newEmail,
               existingStaff.Password,
               It.IsAny<ICollection<Permission>>()
            ), Times.Once);

            _mockEmailProvider.Verify(emailProvider => emailProvider.SendEmail(
                It.Is<string>(e => e == newEmail),
                "Email Changed",
                It.Is<string>(body => body.Contains("new email"))
            ), Times.Once);

            Assert.Equal(newEmail, capturedEmail);
            Assert.NotEqual(existingStaff.Email, capturedEmail);





        }

        [Fact]
        public async Task UpdateStaff_WithEmailAndPasswordChange()
        {
            string newName = "";
            string newTitle = "";
            string newEmail = "john.updated@example.com";
            bool regeneratePassword = true;
            string password = "";
            var permissions = new List<string>();

            User existingStaff = new User
            {
                Id = "staff123",
                Name = "John Smith",
                Title = "Manager",
                Email = "JohnSmith@gmail.com",
                Password = "oldhashedpassword",
                Type = UserType.STAFF,
                TenantId = "tenant-123",
                Permissions = new List<Permission>()
            };

            _mockUserRepository.Setup(repo => repo.GetUserById(existingStaff.Id)).ReturnsAsync(existingStaff);

            _mockUserRepository.Setup(r => r.UpdateUser(
            existingStaff.Id,
            existingStaff.Name,
            existingStaff.Title,
            newEmail,
            It.Is<string>(p => p != existingStaff.Password),
            It.IsAny<List<Permission>>()
            )).Returns(Task.CompletedTask);

            await _staffService.UpdateStaff(existingStaff.Id, "Test Tenant", existingStaff.TenantId!, TenantType.SINGLE_CLASS, newName, newTitle,newEmail, regeneratePassword, password, permissions);

            _mockEmailProvider.Verify(emailProvider => emailProvider.SendEmail(
                It.Is<string>(e => e == newEmail),
                "Credentials Changed",
                It.Is<string>(body => body.Contains("new email") && body.Contains("new password"))
            ), Times.Once);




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
                Type = UserType.STAFF
            });
            _mockUserRepository.Setup(repo => repo.DeleteUser(staffId)).Returns(Task.CompletedTask);
            _mockRefreshTokenRepository.Setup(repo => repo.DeleteTokensByUserId(staffId)).Returns(Task.CompletedTask);
            await _staffService.DeleteStaff(staffId, testTenantId);
            _mockUserRepository.Verify(repo => repo.GetUserById(staffId), Times.Once);
            _mockUserRepository.Verify(repo => repo.DeleteUser(staffId), Times.Once);
            _mockRefreshTokenRepository.Verify(repo => repo.DeleteTokensByUserId(staffId), Times.Once);
        }
    }
}
