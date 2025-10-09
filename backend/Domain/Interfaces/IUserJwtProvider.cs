using Domain.Entities;
using Domain.Enums;

namespace Domain.Interfaces;

public interface IUserJwtProvider
{
	string CreateToken(string id, string name, string email, Tenant? tenant, UserType type, IEnumerable<Permission> permissions);
}
