using Domain.Entities;
using Domain.Exceptions;
using Domain.Interfaces;
using Microsoft.Extensions.Options;

namespace Application.Services;

public class PlanEnforcementService(ITenantRepository tenantRepository, IUserRepository userRepository, IOptions<BillingConfig> billingConfig) : IPlanEnforcementService
{
    private readonly ITenantRepository _tenantRepository = tenantRepository;
    private readonly IUserRepository _userRepository = userRepository;
    private readonly BillingConfig _config = billingConfig.Value;

    public async Task CheckStaffLimitAsync(string tenantId)
    {
        var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
        if (tenant.Plan == null) return;

        var planName = tenant.Plan.ToString();
        if (_config.BillingPlans.TryGetValue(planName, out var planConfig))
        {
            if (planConfig.MaxStaff == -1) return; // Unlimited

            var currentStaffCount = (await _userRepository.GetAllStaffByTenantId(tenantId)).Count;
            if (currentStaffCount >= planConfig.MaxStaff)
            {
                throw new PlanLimitReachedException("PLAN_LIMIT_REACHED: Maximum staff limit reached for your current plan.");
            }
        }
    }

    public async Task CheckStudentLimitAsync(string tenantId, int countToAdd = 1)
    {
        var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
        if (tenant.Plan == null) return;

        var planName = tenant.Plan.ToString();
        if (_config.BillingPlans.TryGetValue(planName, out var planConfig))
        {
            if (planConfig.MaxStudents == -1) return; // Unlimited

            var currentStudentCount = (await _userRepository.GetAllStudentsByTenantId(tenantId)).Count;
            if (currentStudentCount + countToAdd > planConfig.MaxStudents)
            {
                throw new PlanLimitReachedException("PLAN_LIMIT_REACHED: Maximum student limit reached for your current plan.");
            }
        }
    }

    public async Task CheckAIQuizFeatureAsync(string tenantId)
    {
        var tenant = await _tenantRepository.GetTenantById(tenantId) ?? throw new TenantNotFoundException();
        if (tenant.Plan == null) return;

        var planName = tenant.Plan.ToString();
        if (_config.BillingPlans.TryGetValue(planName, out var planConfig))
        {
            if (!planConfig.AllowAIQuiz)
            {
                throw new PlanLimitReachedException("AI_QUIZ_NOT_ALLOWED: AI quiz generation is not supported on your current plan.");
            }
        }
    }
}
