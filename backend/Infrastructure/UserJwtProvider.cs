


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

	public string CreateToken(string id, string name, string email, UserType type, IEnumerable<Permission> permissions)
	{

		var claims = new List<Claim>
		{
			new(JwtRegisteredClaimNames.Sub, id),
			new(JwtRegisteredClaimNames.Email, email),
			new(JwtRegisteredClaimNames.Name, name),
			new("type", type.ToString())
		};

		var permissionsArray = permissions.Select(p => p.Type.ToString());
		claims.Add(new Claim("permissions", JsonSerializer.Serialize(permissionsArray), JsonClaimValueTypes.JsonArray));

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
