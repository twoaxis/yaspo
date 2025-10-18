using Domain.Entities;
using Domain.Interfaces;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Application.Services
{
    public class VerificationService :IVerificationService
    {

        public readonly IEmailProvider _emailProvider;
        public readonly IVerificationTokenRepository _verificationTokenRepository;
        public readonly IUserRepository _userRepository;

        public VerificationService(IEmailProvider emailProvider , IVerificationTokenRepository verificationTokenRepository ,IUserRepository userRepository)
        {
            _emailProvider = emailProvider;
            _verificationTokenRepository = verificationTokenRepository;
            _userRepository = userRepository;
        }
        public async Task<string> GenerateVerificationToken(string email)
        {

            var token = Convert.ToBase64String(Guid.NewGuid().ToByteArray())
                 .Replace("+", "-")
                 .Replace("/", "_")
                 .Replace("=", ""); ;

            var verificationToken = new VerificationToken
            {
                Token = token,
                Email = email,
                Expiration = DateTime.UtcNow.AddHours(24)
            };

            await _verificationTokenRepository.AddAsync(verificationToken);
            return token;


        }

        public Task<bool> SendVerificationEmail(string email, string token)
        {
            try
            {
                var appBaseUrl = Environment.GetEnvironmentVariable("APP_BASE_URL") ?? "https://localhost:7215";
                var verificationLink = $"{appBaseUrl}api/auth/verify/?token={token}";
                var subject = "Verify your email address";
                var body = $"Please verify your email by clicking on the following link: {verificationLink}";
                _emailProvider.SendEmail(email, subject, body);
                return Task.FromResult(true);

            }
            catch (Exception ex)
            {
                return Task.FromResult(false);

            }
        }

        public async Task<bool> VerifyEmail(string token)
        {
            var verficationToken = await _verificationTokenRepository.GetValidTokenAsync(token);
            if (verficationToken == null)
            {
                throw new Exception("Invalid or expired token");
            }

            var user = await _userRepository.GetUserByEmail(verficationToken.Email);
            if (user == null)
            {
                throw new Exception("User not found");
            }

            user.EmailVerified = true;
            await _userRepository.UpdateUser(user);

            await _verificationTokenRepository.RemoveAsync(verficationToken);

            return true;
        }
    }
}
