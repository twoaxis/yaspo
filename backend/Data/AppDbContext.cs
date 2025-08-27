using Microsoft.EntityFrameworkCore;
using Domain.Entities;

namespace Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
	public DbSet<User> Users => Set<User>();
	public DbSet<Tenant> Tenants => Set<Tenant>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
	{
		base.OnModelCreating(modelBuilder);

		modelBuilder.Entity<User>(action =>
		{
			action.ToTable("users");
			action.HasKey(u => u.Id);
			action.Property(u => u.Id).HasColumnName("id");
			action.Property(u => u.Name).HasColumnName("name").IsRequired();
			action.Property(u => u.Email).HasColumnName("email").IsRequired();
            action.Property(u => u.Password).HasColumnName("password").IsRequired();
			action.Property(u => u.Type).HasColumnName("type").HasConversion<string>();
			action.Property(u => u.Type).HasColumnName("type").HasConversion<string>();
            action.Property(u => u.TenantId).HasColumnName("tenant");
			action.HasOne(u => u.Tenant).WithMany().HasForeignKey(u => u.TenantId);
        });

        modelBuilder.Entity<Tenant>(action =>
        {
            action.ToTable("tenant");
            action.HasKey(u => u.Id);
            action.Property(u => u.Id).HasColumnName("id");
            action.Property(u => u.Name).HasColumnName("name").IsRequired();
			action.Property(u => u.Type).HasColumnName("type").HasConversion<string>();
        });
    }
}
