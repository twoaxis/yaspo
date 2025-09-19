


using Domain.Entities;
using Domain.Enums;
using Domain.Interfaces;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using System.Text.Json;

namespace Infrastructure;

public class UserJwtProvider(string secret) : IUserJwtProvider
{
	private readonly string _secret = secret;

	public string CreateToken(string id, string name, string email, Tenant? tenant, UserType type)
	{
		var tenantJson = tenant != null ? JsonSerializer.Serialize(new
		{
			id = tenant.Id,
			name = tenant.Name,
			type = tenant.Type
		}) : JsonSerializer.Serialize(new { });

		var claims = new[]
		{
			new Claim(JwtRegisteredClaimNames.Sub, id),
			new Claim(JwtRegisteredClaimNames.Email, email),
			new Claim(JwtRegisteredClaimNames.Name, name),
			new Claim("name", name),
			new Claim("tenant", tenantJson, JsonClaimValueTypes.Json),
			new Claim("type", type.ToString())
		};

		var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(_secret));
		var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

		var token = new JwtSecurityToken(
			issuer: "yaspo.twoaxis.org",
			audience: "yaspo.twoaxis.org",
			claims: claims,
			expires: DateTime.UtcNow.AddMinutes(10),
			signingCredentials: creds
		);

		return new JwtSecurityTokenHandler().WriteToken(token);

	}
}
