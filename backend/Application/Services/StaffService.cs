using Application.DTOs.Staff;
using Domain.Entities;
using Domain.Enums;
using Domain.Exceptions;
using Domain.Interfaces;
using System;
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



        public async Task AddStaff(string tenantName, string tenantId, TenantType tenantType, string name, string email, bool autogeneratePassword, string password, bool sendInstructions)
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
            await _userRepository.CreateUser(uuid, name, email, hashedPassword, UserType.STAFF, tenantId.ToString(), []);

            if (autogeneratePassword || sendInstructions)
            {
                _emailProvider.SendEmail(email, "Access", $"You've been added to {tenantName} as a staff. Here's your password: {userPassword}");
            }



        }

        public async Task UpdateStaff(string staffId, string tenantName, string tenantId, TenantType tenantType, string name, string email, bool regeneratePassword, string password ,ICollection<string> permissions)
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
          
            string userPassword;
            bool flag = false;
            if (regeneratePassword)
            {
                userPassword = GenerateRandomPassword();
                flag = true;
            }
            else
            {
                if (string.IsNullOrEmpty(password))
                {
                    userPassword = existingStaff.Password;
                }
                else
                {
                    userPassword = password;
                    flag = true;


                }
            }
            var hashedPassword = BCrypt.Net.BCrypt.HashPassword(userPassword, 10);


            if ((existingStaff.Email != email) && flag )
            {
                _emailProvider.SendEmail(email, "Access", $"Your credentials for {tenantName} have been updated. Here's your new password: {userPassword}");
            }
            else if (string.IsNullOrEmpty(email) && flag)
            {
                email = existingStaff.Email;
                _emailProvider.SendEmail(email, "Access", $"Your credentials for {tenantName} have been updated. Here's your new password: {userPassword}");
            }
            else if(existingStaff.Email != email)
            {
                _emailProvider.SendEmail(email , "Notification", $"Your email for {tenantName} has been updated.");
            }

            if(string.IsNullOrEmpty(name))
            {
                name = existingStaff.Name;
            }
            List<Permission> Permissions = new List<Permission>();
            
            foreach (var permission in permissions)
            {
                if (!Permissions.Any(p => p.Type.ToString() == permission))
                {
                    Permissions.Add(new Permission { Type = Enum.Parse<PermissionType>(permission), UserId = staffId });
                }
            }
            Console.WriteLine(Permissions);
            Console.WriteLine(Permissions.Count);
            await _userRepository.UpdateUser(staffId, name, email, hashedPassword, []);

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
