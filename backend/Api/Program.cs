using Amazon.S3;
using Api.Authorization;
using Api.Middleware;
using Api.Filters;
using Application.Services;
using Data;
using Data.Repositories;
using Domain.Enums;
using Domain.Interfaces;
using Infrastructure;
using Microsoft.AspNetCore.Authorization;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using System.Text;

var builder = WebApplication.CreateBuilder(args);

var conn = builder.Configuration.GetConnectionString("DefaultConnection");

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(options =>
{
	options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
	{
		Description = "JWT Authorization header using the Bearer scheme. Example: \"Authorization: Bearer {token}\"",
		Name = "Authorization",
		In = ParameterLocation.Header,
		Type = SecuritySchemeType.Http,
		Scheme = "Bearer"
	});

	options.AddSecurityRequirement(new OpenApiSecurityRequirement
	{
		{
			new OpenApiSecurityScheme
			{
				Reference = new OpenApiReference
				{
					Type = ReferenceType.SecurityScheme,
					Id = "Bearer"
				}
			},
			Array.Empty<string>()
		}
	});
});
builder.Services.AddDbContext<AppDbContext>(options => options.UseMySql(conn, ServerVersion.AutoDetect(conn)));

builder.Configuration.AddJsonFile("plans.config.json", optional: false, reloadOnChange: true);
builder.Services.Configure<Domain.Entities.BillingConfig>(builder.Configuration);

builder.Services.AddScoped<AuthService>();
builder.Services.AddScoped<TenantService>();
builder.Services.AddScoped<StudentService>();
builder.Services.AddScoped<GradeSheetService>();
builder.Services.AddScoped<StaffService>();
builder.Services.AddScoped<AnnouncementService>();
builder.Services.AddScoped<QuizService>();
builder.Services.AddScoped<AssignmentService>();
builder.Services.AddScoped<UserService>();
builder.Services.AddScoped<ClassService>();
builder.Services.AddScoped<MeetingService>();
builder.Services.AddScoped<BillingService>();

builder.Services.AddScoped<IPlanEnforcementService, PlanEnforcementService>();

builder.Services.AddScoped<IUserRepository, UserRepository>();
builder.Services.AddScoped<ITenantRepository, TenantRepository>();
builder.Services.AddScoped<IClassRepository, ClassRepository>();
builder.Services.AddScoped<IGradeSheetRepository, GradeSheetRepository>();
builder.Services.AddScoped<IRefreshTokenRepository, RefreshTokenRepository>();
builder.Services.AddScoped<IPasswordResetTokenRepository, PasswordResetTokenRepository>();
builder.Services.AddScoped<IEmailVerificationTokenRepository, EmailVerificationTokenRepository>();
builder.Services.AddScoped<IAnnouncementRepository, AnnouncementRepository>();
builder.Services.AddScoped<IAssignmentRepository, AssignmentRepository>();
builder.Services.AddScoped<IFcmTokenRepository, FcmTokenRepository>();
builder.Services.AddScoped<IMeetingRepository, MeetingRepository>();
builder.Services.AddScoped<IQuizRepository, QuizRepository>();

builder.Services.AddScoped<IUserJwtProvider, UserJwtProvider>(sp =>
{
	var config = sp.GetRequiredService<IConfiguration>();
	var secret = config["Jwt:Secret"];
	return new UserJwtProvider(secret!);
});

builder.Services.AddScoped<INotificationProvider, NotificationProvider>(sp =>
{
	var config = sp.GetRequiredService<IConfiguration>();
	var secret = config["Firebase:ServiceAccount"];
	return new NotificationProvider(secret!);
});

builder.Services.AddScoped<IEmailProvider, CompositeEmailProvider>(sp =>
{
	var config = sp.GetRequiredService<IConfiguration>();
	var discordUrl = config["DiscordWebhook"];
	var discordProvider = new DiscordWebhookProvider(discordUrl!);

	var gmailFrom = config["GmailSmtp:FromAddress"] ?? "";
	var gmailUsername = config["GmailSmtp:Username"] ?? "";
	var gmailPassword = config["GmailSmtp:Password"] ?? "";
	var gmailProvider = new GmailSmtpProvider(gmailFrom, gmailUsername, gmailPassword);

	return new CompositeEmailProvider([discordProvider, gmailProvider]);
});

builder.Services.AddScoped<IAIProvider, OllamaProvider>(sp =>
{
	var config = sp.GetRequiredService<IConfiguration>();
	var apiUrl = config["Ollama:Url"] ?? throw new InvalidOperationException("Ollama:Url is not configured.");
	var apiKey = config["Ollama:ApiKey"] ?? "";
	var modelName = config["Ollama:Model"] ?? "gemma4";
	return new OllamaProvider(apiUrl, apiKey, modelName);
});

builder.Services.AddScoped<TenantFilter>();

builder.Services.AddSingleton<IAuthorizationHandler, PermissionHandler>();
builder.Services.AddSingleton<IAmazonS3>(sp => new AmazonS3Client(
	sp.GetRequiredService<IConfiguration>()["AWS:AccessKey"],
	sp.GetRequiredService<IConfiguration>()["AWS:SecretKey"],
	Amazon.RegionEndpoint.GetBySystemName(sp.GetRequiredService<IConfiguration>()["AWS:Region"])
));
builder.Services.AddScoped<IS3Storage>(provider =>
{
	var s3Client = provider.GetRequiredService<IAmazonS3>();

	return new S3Storage(s3Client, provider.GetRequiredService<IConfiguration>()["AWS:BucketName"]!);
});

builder.Services.AddCors(options =>
{
	options.AddPolicy("AllowAll", corsPolicyBuilder => corsPolicyBuilder.AllowAnyOrigin().AllowAnyMethod().AllowAnyHeader());
});

builder.Services.AddAuthentication("JwtBearer")
	.AddJwtBearer("JwtBearer", options =>
	{
		options.TokenValidationParameters = new TokenValidationParameters
		{
			ValidateIssuer = true,
			ValidIssuer = "yaspo.twoaxis.org",

			ValidateAudience = true,
			ValidAudience = "yaspo.twoaxis.org",
            ValidateLifetime = true,
			ValidateIssuerSigningKey = true,
			IssuerSigningKey = new SymmetricSecurityKey(
				Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Secret"]!)
			)
		};
	});

builder.Services.AddAuthorizationBuilder()
	.AddPolicy("RequireStaff", policy => policy.RequireClaim("type", "STAFF"))
	.AddPolicy("RequireStudent", policy => policy.RequireClaim("type", "STUDENT"))
	.AddPolicy("RequireManageTenant", policy => policy.Requirements.Add(new PermissionRequirement(PermissionType.MANAGE_TENANT)))
	.AddPolicy("RequireManageStudents", policy => policy.Requirements.Add(new PermissionRequirement(PermissionType.MANAGE_STUDENTS)))
	.AddPolicy("RequireManageStaff", policy => policy.Requirements.Add(new PermissionRequirement(PermissionType.MANAGE_STAFF)))
	.AddPolicy("RequireEducator", policy => policy.Requirements.Add(new PermissionRequirement(PermissionType.EDUCATOR)))
	.AddPolicy("RequireManageSelfProfile", policy => policy.Requirements.Add(new PermissionRequirement(PermissionType.MANAGE_SELF_PROFILE)))
	.AddPolicy("RequireManageClasses", policy => policy.Requirements.Add(new PermissionRequirement(PermissionType.MANAGE_CLASSES)))
	.AddPolicy("RequireManageBilling", policy => policy.Requirements.Add(new PermissionRequirement(PermissionType.MANAGE_BILLING)))
	.AddPolicy("RequireViewAllClasses", policy => policy.RequireAssertion(context =>
	{
		var permissions = context.User
			.FindAll("permissions")
			.Select(p => p.Value);

		return permissions.Contains(PermissionType.MANAGE_CLASSES.ToString()) ||
			   permissions.Contains(PermissionType.MANAGE_STUDENTS.ToString()) ||
			   permissions.Contains(PermissionType.MANAGE_STAFF.ToString());
	}))
	.AddPolicy("RequireStudentOrEducator", policy =>
		policy.RequireAssertion(context =>
		{
			if (context.User.HasClaim("type", "STUDENT"))
				return true;

			var permissions = context.User
				.FindAll("permissions")
				.Select(p => p.Value);

			return permissions.Contains(
				PermissionType.EDUCATOR.ToString());
		})); // TODO: Refactor, this is not clean.

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
	app.UseSwagger();
	app.UseSwaggerUI();
}

app.UseHttpsRedirection();

app.UseCors("AllowAll");
app.UseMiddleware<ExceptionMiddleware>();
app.UseAuthentication();
app.UseAuthorization();

app.MapControllers();
app.Run();
