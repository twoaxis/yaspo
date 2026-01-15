using Microsoft.EntityFrameworkCore;
using Domain.Entities;

namespace Data;

public class AppDbContext(DbContextOptions<AppDbContext> options) : DbContext(options)
{
	public DbSet<User> Users => Set<User>();
	public DbSet<Tenant> Tenants => Set<Tenant>();
	public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();
	public DbSet<Class> Classes => Set<Class>();
	public DbSet<Permission> Permissions => Set<Permission>();
	public DbSet<Announcement> Announcements => Set<Announcement>();
	public DbSet<GradeSheet> GradeSheets => Set<GradeSheet>();
	public DbSet<GradeRecord> GradeRecords => Set<GradeRecord>();
	public DbSet<Assignment> Assignments => Set<Assignment>();

	public DbSet<FcmToken> FcmTokens => Set<FcmToken>();
	 
    protected override void OnModelCreating(ModelBuilder modelBuilder)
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
            action.Property(u => u.TenantId).HasColumnName("tenant");
			action.HasOne(u => u.Tenant).WithMany().HasForeignKey(u => u.TenantId);
			action.HasMany(u => u.Classes).WithMany(c => c.Users).UsingEntity<Dictionary<string, object>>(
				"user_classes", j => j
				  .HasOne<Class>()
				  .WithMany()
				  .HasForeignKey("class_id")
				  .OnDelete(DeleteBehavior.Cascade),
			  j => j
				  .HasOne<User>()
				  .WithMany()
				  .HasForeignKey("user_id")
				  .OnDelete(DeleteBehavior.Cascade),
			  j =>
			  {
				  j.ToTable("user_classes");
				  j.HasKey("user_id", "class_id");
			  });
        });

        modelBuilder.Entity<Tenant>(action =>
        {
            action.ToTable("tenants");
            action.HasKey(u => u.Id);
            action.Property(u => u.Id).HasColumnName("id");
            action.Property(u => u.Name).HasColumnName("name").IsRequired();
			action.Property(u => u.Type).HasColumnName("type").HasConversion<string>();
        });

		modelBuilder.Entity<RefreshToken>(action => 
		{
			action.ToTable("refresh_tokens"); 
			action.HasKey(r => r.Token);
			action.Property(r => r.Token).HasColumnName("token").IsRequired();
			action.Property(r => r.ExpiresAt).HasColumnName("expires_at").IsRequired().HasDefaultValueSql("CURRENT_TIMESTAMP");
			action.Property(r => r.UserId).HasColumnName("user");
			action.HasOne(r => r.User).WithMany().HasForeignKey(r => r.UserId); 
		});

		modelBuilder.Entity<Class>(action =>
		{
			action.ToTable("classes");
			action.HasKey(r => r.Id);
			action.Property(u => u.Id).HasColumnName("id");
			action.Property(u => u.Name).HasColumnName("name");
			action.Property(u => u.TenantId).HasColumnName("tenant");
			action.HasOne(u => u.Tenant).WithMany().HasForeignKey(r => r.TenantId);
		});

		modelBuilder.Entity<Permission>(action =>
		{
			action.ToTable("permissions");
			action.HasKey(p => p.Id);
			action.Property(p => p.Type).HasColumnName("type").HasConversion<string>();
			action.Property(p => p.UserId).HasColumnName("user_id");
			action.HasOne(p => p.User).WithMany(u => u.Permissions).HasForeignKey(p => p.UserId);
		});

		modelBuilder.Entity<Announcement>(action => 
		{
			action.ToTable("announcements");
			action.HasKey(a => a.Id);
			action.Property(a => a.Id).HasColumnName("id").IsRequired();
			action.Property(a => a.Content).HasColumnName("content").IsRequired();
			action.Property(a => a.ClassId).HasColumnName("class_id").IsRequired();
			action.Property(a => a.AuthorId).HasColumnName("author_id").IsRequired();
			action.HasOne(a => a.Author).WithMany().HasForeignKey(a => a.AuthorId);
			action.HasOne(a => a.Class).WithMany().HasForeignKey(a => a.ClassId);
		});

		modelBuilder.Entity<GradeSheet>(action =>
		{
			action.ToTable("grade_sheets");
			action.HasKey(s => s.Id);
			action.Property(s => s.Id).HasColumnName("id").IsRequired();
			action.Property(s => s.IsVisible).HasColumnName("is_visible").IsRequired();
			action.Property(s => s.Name).HasColumnName("name").IsRequired();
			action.Property(s => s.ClassId).HasColumnName("class_id").IsRequired();
			action.Property(s => s.CreatedAt).HasColumnName("created_at").IsRequired();
			action.HasOne(s => s.Class).WithMany().HasForeignKey(s => s.ClassId);
			action.HasMany(s => s.Grades).WithOne(g => g.GradeSheet).HasForeignKey(g => g.GradeSheetId);
		});

		modelBuilder.Entity<GradeRecord>(action =>
		{
			action.ToTable("grade_records");
			action.HasKey(g => g.Id);
			action.Property(g => g.Id).HasColumnName("id").IsRequired();
			action.Property(g => g.GradeSheetId).HasColumnName("grade_sheet_id").IsRequired();
			action.Property(g => g.StudentId).HasColumnName("student_id").IsRequired();
			action.Property(g => g.Grade).HasColumnName("grade").IsRequired();
			action.HasOne(g => g.GradeSheet).WithMany(g => g.Grades).HasForeignKey(g => g.GradeSheetId);
		});
	}

		modelBuilder.Entity<FcmToken>(action =>
		{
			action.ToTable("fcm_tokens");
			action.HasKey(f => f.Token);
			action.Property(f => f.Token).HasColumnName("token").IsRequired(); 
			action.Property(f => f.UserId).HasColumnName("user_id").IsRequired(); 
			action.HasOne(f => f.User).WithMany().HasForeignKey(f => f.UserId); 
			
			
		});

	}
		modelBuilder.Entity<Assignment>(action =>
        {
            action.ToTable("assignments");
            action.HasKey(a => a.Id);
            action.Property(a => a.Id).HasColumnName("id").IsRequired();
            action.Property(a => a.Title).HasColumnName("title").IsRequired();
            action.Property(a => a.Description).HasColumnName("description").IsRequired();
			action.Property(a => a.MaxGrade).HasColumnName("max_grade").IsRequired();
            action.Property(a => a.CreatedAt).HasColumnName("created_at").IsRequired();
            action.Property(a => a.DueDate).HasColumnName("due_date").IsRequired();
            action.Property(a => a.ClassId).HasColumnName("class_id").IsRequired();
            action.HasOne(a => a.Class).WithMany().HasForeignKey(a => a.ClassId);
            action.Property(a => a.AuthorId).HasColumnName("author_id").IsRequired();
            action.HasOne(a => a.Author).WithMany().HasForeignKey(a => a.AuthorId);
        });
    }

		modelBuilder.Entity<Assignment>(action =>
        {
            action.ToTable("assignments");
            action.HasKey(a => a.Id);
            action.Property(a => a.Id).HasColumnName("id").IsRequired();
            action.Property(a => a.Title).HasColumnName("title").IsRequired();
            action.Property(a => a.Description).HasColumnName("description").IsRequired();
			action.Property(a => a.MaxGrade).HasColumnName("max_grade").IsRequired();
            action.Property(a => a.CreatedAt).HasColumnName("created_at").IsRequired();
            action.Property(a => a.DueDate).HasColumnName("due_date").IsRequired();
            action.Property(a => a.ClassId).HasColumnName("class_id").IsRequired();
            action.HasOne(a => a.Class).WithMany().HasForeignKey(a => a.ClassId);
            action.Property(a => a.AuthorId).HasColumnName("author_id").IsRequired();
            action.HasOne(a => a.Author).WithMany().HasForeignKey(a => a.AuthorId);
        });
    }
}
