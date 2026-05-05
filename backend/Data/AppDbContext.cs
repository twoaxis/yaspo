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
	public DbSet<AssignmentSubmission> AssignmentSubmissions => Set<AssignmentSubmission>();
	public DbSet<FcmToken> FcmTokens => Set<FcmToken>();
    public DbSet<Quiz> Quizzes => Set<Quiz>();
	public DbSet<QuizSession> QuizSessions => Set<QuizSession>();
	public DbSet<QuizSubmission> QuizSubmissions => Set<QuizSubmission>();
	public DbSet<QuizSubmissionAnswer> QuizSubmissionAnswers => Set<QuizSubmissionAnswer>();
	public DbSet<Question> Questions => Set<Question>();
    public DbSet<Answer> Answers => Set<Answer>();
	public DbSet<PasswordResetToken> PasswordResetTokens => Set<PasswordResetToken>();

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
			action.Property(u => u.CreatedAt).HasColumnName("created_at").HasDefaultValue(new DateTime(2026, 1, 1));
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
			action.Property(t => t.Plan).HasColumnName("plan");
			action.Property(t => t.NextPaymentDate).HasColumnName("next_payment_date");
			action.Property(t => t.IsCancelled).HasColumnName("is_cancelled").HasDefaultValue(false);
			action.HasOne(t => t.PaymentCard).WithOne(p => p.Tenant).HasForeignKey<PaymentCard>(p => p.TenantId);
		});

		modelBuilder.Entity<PaymentCard>(action =>
		{
			action.ToTable("payment_cards");
			action.HasKey(p => p.Id);
			action.Property(p => p.Id).HasColumnName("id").IsRequired();
			action.Property(p => p.CardNumber).HasColumnName("card_number").IsRequired();
			action.Property(p => p.Expiry).HasColumnName("expiry").IsRequired();
			action.Property(p => p.Cvv).HasColumnName("cvv").IsRequired();
			action.Property(p => p.CardholderName).HasColumnName("cardholder_name").IsRequired();
			action.Property(p => p.TenantId).HasColumnName("tenant_id").IsRequired();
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

		modelBuilder.Entity<Assignment>(action =>
		{
			action.ToTable("assignments");
			action.HasKey(a => a.Id);
			action.Property(a => a.Id).HasColumnName("id").IsRequired();
			action.Property(a => a.Title).HasColumnName("title").IsRequired();
			action.Property(a => a.Description).HasColumnName("description").IsRequired();
			action.Property(a => a.DueDate).HasColumnName("due_date").IsRequired();
			action.Property(a => a.ClassId).HasColumnName("class_id").IsRequired();
			action.Property(a => a.CreatedAt).HasColumnName("created_at").IsRequired();
			action.Property(a => a.MaxGrade).HasColumnName("max_grade").IsRequired();
			action.Property(a => a.IsVisible).HasColumnName("visible").IsRequired();
			action.HasOne(a => a.Class).WithMany().HasForeignKey(a => a.ClassId);
			action.Property(a => a.AuthorId).HasColumnName("author_id").IsRequired();
			action.HasOne(a => a.Author).WithMany().HasForeignKey(a => a.AuthorId);
		});
		modelBuilder.Entity<AssignmentSubmission>(action =>
		{
			action.ToTable("assignment_submissions");
			action.HasKey(a => a.Id);
			action.Property(a => a.Id).HasColumnName("id").IsRequired();
			action.Property(a => a.FileHash).HasColumnName("file_hash").IsRequired();
			action.Property(a => a.SubmittedAt).HasColumnName("submitted_at").IsRequired();
			action.Property(a => a.FileStatus).HasColumnName("file_status").HasConversion<string>();
			action.Property(a => a.AssignmentId).HasColumnName("assignment_id").IsRequired();
			action.Property(a => a.UserId).HasColumnName("user_id").IsRequired();
			action.Property(a => a.Grade).HasColumnName("grade").IsRequired(false).HasDefaultValue(null);
			action.HasOne(a => a.User).WithMany().HasForeignKey(a => a.UserId);
			action.HasOne(a => a.Assignment).WithMany().HasForeignKey(a => a.AssignmentId);
		});

		modelBuilder.Entity<FcmToken>(action =>
		{
			action.ToTable("fcm_tokens");
			action.HasKey(f => f.Token);
			action.Property(f => f.Token).HasColumnName("token").IsRequired();
			action.Property(f => f.UserId).HasColumnName("user_id").IsRequired();
			action.HasOne(f => f.User).WithMany().HasForeignKey(f => f.UserId);
		});

		modelBuilder.Entity<Quiz>(action =>
		{
			action.ToTable("quizzes");
			action.HasKey(q => q.Id);
			action.Property(q => q.Id).HasColumnName("id").IsRequired();
			action.Property(q => q.Title).HasColumnName("title").IsRequired();
			action.Property(q => q.IsPublished).HasColumnName("is_published").IsRequired();
			action.Property(q => q.CreatedAt).HasColumnName("created_at").IsRequired();
			action.Property(q => q.EducatorId).HasColumnName("educator_id").IsRequired();
			action.Property(q => q.TimeLimitInMinutes).HasColumnName("time_limit_in_minutes").IsRequired();
			action.Property(q => q.StartsAt).HasColumnName("starts_at").IsRequired();
			action.Property(q => q.EndsAt).HasColumnName("ends_at").IsRequired();
			action.Ignore(q => q.TotalPoints);
			action.Property(q => q.ClassId).HasColumnName("class_id").IsRequired();
			action.HasOne(q => q.Class).WithMany().HasForeignKey(q => q.ClassId);
			action.HasMany(q => q.Questions).WithOne(qn => qn.Quiz).HasForeignKey(qn => qn.QuizId).OnDelete(DeleteBehavior.Cascade);
		});

		modelBuilder.Entity<QuizSession>(action =>
		{
			action.ToTable("quiz_sessions");
			action.HasKey(qs => qs.Id);
			action.Property(qs => qs.Id).HasColumnName("id").IsRequired();
			action.Property(qs => qs.QuizId).HasColumnName("quiz_id").IsRequired();
			action.Property(qs => qs.UserId).HasColumnName("user_id").IsRequired();
			action.Property(qs => qs.StartTime).HasColumnName("start_time").IsRequired();
			action.Property(qs => qs.EndTime).HasColumnName("end_time").IsRequired();
			action.HasOne(qs => qs.User).WithMany().HasForeignKey(qs => qs.UserId);
			action.HasOne(qs => qs.Quiz).WithMany().HasForeignKey(qs => qs.QuizId);
		});



		modelBuilder.Entity<Question>(action =>
		{
			action.ToTable("questions");
			action.HasKey(q => q.Id);
			action.Property(q => q.Id).HasColumnName("id").IsRequired();
			action.Property(q => q.Title).HasColumnName("title").IsRequired();
			action.Property(q => q.QuizId).HasColumnName("quiz_id").IsRequired();
			action.Property(q => q.Points).HasColumnName("points").IsRequired();
			action.Property(q => q.CorrectAnswerIndex).HasColumnName("correct_answer_index").IsRequired();
			action.HasOne(q => q.Quiz).WithMany(qz => qz.Questions).HasForeignKey(q => q.QuizId);
			action.HasMany(q => q.Answers).WithOne(a => a.Question).HasForeignKey(a => a.QuestionId);

		});

		modelBuilder.Entity<Answer>(action =>
		{
			action.ToTable("answers");
			action.HasKey(a => a.Id);
			action.Property(a => a.Id).HasColumnName("id").IsRequired();
			action.Property(a => a.Text).HasColumnName("text").IsRequired();
			action.Property(a => a.QuestionId).HasColumnName("question_id").IsRequired();
			action.Property(a => a.Order).HasColumnName("order").IsRequired();

		});

		modelBuilder.Entity<QuizSubmission>(action =>
		{
			action.ToTable("quiz_submissions");
			action.HasKey(qs => qs.Id);
			action.Property(qs => qs.Id).HasColumnName("id").IsRequired();
			action.Property(qs => qs.QuizId).HasColumnName("quiz_id").IsRequired();
			action.Property(qs => qs.UserId).HasColumnName("user_id").IsRequired();
			action.Property(qs => qs.SubmittedAt).HasColumnName("submitted_at").IsRequired();
			action.Property(qs => qs.TotalScore).HasColumnName("total_score").IsRequired();
			action.HasOne(qs => qs.User).WithMany().HasForeignKey(qs => qs.UserId);
			action.HasOne(qs => qs.Quiz).WithMany().HasForeignKey(qs => qs.QuizId);
			action.HasMany(qs => qs.Answers).WithOne(a => a.QuizSubmission).HasForeignKey(a => a.QuizSubmissionId);
		});

		modelBuilder.Entity<QuizSubmissionAnswer>(action =>
		{
			action.ToTable("quiz_submission_answers");
			action.HasKey(qsa => qsa.Id);
			action.Property(qsa => qsa.Id).HasColumnName("id").IsRequired();
			action.Property(qsa => qsa.QuizSubmissionId).HasColumnName("quiz_submission_id").IsRequired();
			action.Property(qsa => qsa.QuestionId).HasColumnName("question_id").IsRequired();
			action.Property(qsa => qsa.SelectedAnswerIndex).HasColumnName("selected_answer_index").IsRequired();
			action.HasOne(qsa => qsa.QuizSubmission).WithMany(qs => qs.Answers).HasForeignKey(qsa => qsa.QuizSubmissionId);
			action.HasOne(qsa => qsa.Question).WithMany().HasForeignKey(qsa => qsa.QuestionId);
		});

		modelBuilder.Entity<PasswordResetToken>(action =>
		{
			action.ToTable("password_reset_tokens");
			action.HasKey(t => t.Id);
			action.Property(t => t.Id).HasColumnName("id").IsRequired();
			action.Property(t => t.Code).HasColumnName("code").IsRequired();
			action.Property(t => t.ExpiredAt).HasColumnName("expired_at").IsRequired();
			action.Property(t => t.UserId).HasColumnName("user_id").IsRequired();
			action.HasOne(t => t.User).WithMany().HasForeignKey(t => t.UserId);
		});
	}
}
