using Domain.Interfaces;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Application.Services;

public class BillingBackgroundService(IServiceProvider serviceProvider, ILogger<BillingBackgroundService> logger) : BackgroundService
{
	private readonly IServiceProvider _serviceProvider = serviceProvider;
	private readonly ILogger<BillingBackgroundService> _logger = logger;

	protected override async Task ExecuteAsync(CancellationToken stoppingToken)
	{
		_logger.LogInformation("Billing Background Service started.");

		while (!stoppingToken.IsCancellationRequested)
		{
			try
			{
				await ProcessBillingAsync();
			}
			catch (Exception ex)
			{
				_logger.LogError(ex, "An error occurred while processing billing.");
			}

			// Run every hour
			await Task.Delay(TimeSpan.FromHours(1), stoppingToken);
		}
	}

	private async Task ProcessBillingAsync()
	{
		using var scope = _serviceProvider.CreateScope();
		var tenantRepository = scope.ServiceProvider.GetRequiredService<ITenantRepository>();
		var userRepository = scope.ServiceProvider.GetRequiredService<IUserRepository>();
		var emailProvider = scope.ServiceProvider.GetRequiredService<IEmailProvider>();

		var currentDate = DateTime.UtcNow;
		var dueTenants = await tenantRepository.GetActiveTenantsWithPassedPaymentDate(currentDate);

		foreach (var tenant in dueTenants)
		{
			// Simulate charging the card...

			// Extend next payment date by 1 month
			var newDate = tenant.NextPaymentDate!.Value.AddMonths(1);
			await tenantRepository.UpdateNextPaymentDate(tenant.Id, newDate);

			// Send receipt
			var staff = await userRepository.GetAllStaffByTenantId(tenant.Id);
			// Find staff with MANAGE_TENANT permission to send email to. For simplicity, just use the first staff member if found.
			var admin = staff.FirstOrDefault(u => u.Permissions.Any(p => p.Type == Domain.Enums.PermissionType.MANAGE_TENANT));

			if (admin != null)
			{
				emailProvider.SendEmail(admin.Email, "Yaspo Subscription Receipt", $"Your subscription for {tenant.Plan} plan for {tenant.Name} has been renewed successfully. Next payment is due on {newDate:yyyy-MM-dd}.");
				_logger.LogInformation("Sent billing receipt to {Email} for tenant {TenantId}", admin.Email, tenant.Id);
			}
		}
	}
}
