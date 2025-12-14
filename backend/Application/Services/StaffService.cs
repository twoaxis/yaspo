using Application.DTOs.Staff;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Application.Services
{
    public class StaffService(IUserRepository userRepository, IEmailProvider emailProvider, IRefreshTokenRepository refreshTokenRepository)
    {
        private readonly IUserRepository _userRepository = userRepository;
        private readonly IEmailProvider _emailProvider = emailProvider;
        private readonly IRefreshTokenRepository _refreshTokenRepository = refreshTokenRepository;



        public async Task AddStaff(string tenantName, string tenantId, TenantType tenantType, string name, string title,string email, bool autogeneratePassword, string password, bool sendInstructions)
        {

            var existingStaff = await _userRepository.GetUserByEmail(email);
            if (existingStaff != null)
            {
                throw new UserExistsException();
            }
            string userPassword;
            if (autogeneratePassword)
            {
                userPassword = GenerateRandomPassword();
            }
            else
            {
                if (string.IsNullOrEmpty(password))
                {
                    throw new InvalidCredentialsException();
                }
                userPassword = password;
            }

            var uuid = Guid.NewGuid().ToString();
            var hashedPassword = BCrypt.Net.BCrypt.HashPassword(userPassword, 10);
            await _userRepository.CreateUser(uuid, name,title, email, hashedPassword, UserType.STAFF, tenantId.ToString(), []);

            if (autogeneratePassword || sendInstructions)
            {
                _emailProvider.SendEmail(email, "Access", $"You've been added to {tenantName} as a staff. Here's your password: {userPassword}");
            }



        }

        public async Task UpdateStaff(string staffId, string tenantName, string tenantId, TenantType tenantType, string name, string title, string email, bool regeneratePassword, string password, ICollection<string> permissions)
        {
            var existingStaff = await _userRepository.GetUserById(staffId) ?? throw new UserNotFoundException();

            if (existingStaff.TenantId != tenantId)
            {
                throw new InvalidTenantException();
            }
            if (existingStaff.Type != UserType.STAFF)
            {
                throw new InvalidUserTypeException();
            }

            string newPassword = "";
            bool changedPassword = false;
            if (regeneratePassword)
            {
                newPassword = GenerateRandomPassword();
                changedPassword = true;
            }
            else
            {
                if (!string.IsNullOrEmpty(password))
                {
                    newPassword = password;
                    changedPassword = true;
                }
            }
            var hashedPassword = changedPassword ? BCrypt.Net.BCrypt.HashPassword(newPassword, 10) : existingStaff.Password;

            name = string.IsNullOrEmpty(name) ? existingStaff.Name : name;
            title = string.IsNullOrEmpty(title) ? existingStaff.Title : title;
            email = string.IsNullOrEmpty(email) ? existingStaff.Email : email;
            bool emailChanged = !string.IsNullOrWhiteSpace(email) && email != existingStaff.Email;

            if (changedPassword && emailChanged)
            {
                _emailProvider.SendEmail(email, "Credentials Changed", $"Your email and password for {tenantName} have been changed. Your new email is: {email} and your new password is: {newPassword}");
            }
            else if (emailChanged)
            {
                _emailProvider.SendEmail(email, "Email Changed", $"Your email for {tenantName} has been changed. Your new email is: {email}");
            }
            else if (changedPassword)
            {
                _emailProvider.SendEmail(email, "Password Changed", $"Your password for {tenantName} has been changed. Your new password is: {newPassword}");
            }

            List<Permission> Permissions = new List<Permission>();

            if (permissions == null || permissions.Count == 0)
            {
                Permissions = existingStaff.Permissions.ToList();
            }
            else
            {
                foreach (var p in permissions)
                {
                    if (!Enum.TryParse<PermissionType>(p, true, out var parsed))
                        throw new InvalidPermissionException();

                    Permissions.Add(new Permission
                    {
                        Type = parsed,
                        UserId = staffId
                    });
                }

            }
            await _userRepository.UpdateUser(staffId, name, title, email, hashedPassword, Permissions);
        }

        public async Task UpdateSelfProfile(string staffId, string tenantName, string tenantId, TenantType tenantType, string name, string title){

            var existingStaff = await _userRepository.GetUserById(staffId) ?? throw new UserNotFoundException();

            if (existingStaff.TenantId != tenantId)
            {
                throw new InvalidTenantException();
            }
            if (existingStaff.Type != UserType.STAFF)
            {
                throw new InvalidUserTypeException();
            }

            name = string.IsNullOrEmpty(name) ? existingStaff.Name : name;
            title = string.IsNullOrEmpty(title) ? existingStaff.Title : title;

            await _userRepository.UpdateUser(staffId, name, title, existingStaff.Email, existingStaff.Password, existingStaff.Permissions);




        }


        public async Task DeleteStaff(string staffId , string tenantId)
        {
           var existingStaff = await _userRepository.GetUserById(staffId);
            if(existingStaff == null)
            {
                throw new UserNotFoundException();
            }
            if (existingStaff.TenantId != tenantId)
            {
                throw new InvalidTenantException();
            }
            if(existingStaff.Type != UserType.STAFF)
            {
                throw new InvalidUserTypeException();
            }

            await _refreshTokenRepository.DeleteTokensByUserId(staffId);
            await _userRepository.DeleteUser(staffId);

        }

        private string GenerateRandomPassword()
        {

            var random = new Random();
            const string chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*()";
            return new string(Enumerable.Repeat(chars, 12)
              .Select(s => s[random.Next(s.Length)]).ToArray());

        }
    }
}
