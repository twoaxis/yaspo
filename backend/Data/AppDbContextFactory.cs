using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace Data;

public class AppDbContextFactory : IDesignTimeDbContextFactory<AppDbContext>
{
	public AppDbContext CreateDbContext(string[] args)
	{
		var optionsBuilder = new DbContextOptionsBuilder<AppDbContext>();

		optionsBuilder.UseMySql(
			"server=localhost;user=root;password=root;database=yaspo",
			new MySqlServerVersion(new Version(8, 0, 36))
		);

		return new AppDbContext(optionsBuilder.Options);
	}
}
