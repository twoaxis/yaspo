using Domain.Exceptions;
using Domain.Interfaces;

namespace Application.Services;

public class PasswordResetService(
    IUserRepository userRepository,
    IPasswordResetTokenRepository passwordResetTokenRepository,
    IEmailProvider emailProvider)
{
    private readonly IUserRepository _userRepository = userRepository;
    private readonly IPasswordResetTokenRepository _passwordResetTokenRepository = passwordResetTokenRepository;
    private readonly IEmailProvider _emailProvider = emailProvider;

    public async Task RequestPasswordReset(string email)
    {
        var user = await _userRepository.GetUserByEmail(email);

        if (user == null)
            return;

        var otp = new Random().Next(100000, 999999).ToString();

        await _passwordResetTokenRepository.DeleteByUserId(user.Id);

        await _passwordResetTokenRepository.CreateResetPassword(
            id: Guid.NewGuid().ToString(),
            userId: user.Id,
            code: otp,
            expiredAt: DateTime.UtcNow.AddMinutes(10)
        );

        _emailProvider.SendEmail(user.Email, "Reset Password", $"Your OTP is {otp}");
    }

    public async Task VerifyPasswordReset(string email, string otp)
    {
        var user = await _userRepository.GetUserByEmail(email) ?? throw new UserNotFoundException();

        var token = await _passwordResetTokenRepository.GetLatestByUserId(user.Id) ?? throw new InvalidTokenException();

        if (token.ExpiredAt <= DateTime.UtcNow)
            throw new InvalidCredentialsException();

        if (token.Code != otp)
            throw new InvalidTokenException();
    }

    public async Task SubmitPasswordReset(string email, string otp, string newPassword)
    {
        await VerifyPasswordReset(email, otp);

        var user = await _userRepository.GetUserByEmail(email) ?? throw new UserNotFoundException();

        var hashed = BCrypt.Net.BCrypt.HashPassword(newPassword);
        await _userRepository.SetUserPassword(user.Id, hashed);
    }
}

