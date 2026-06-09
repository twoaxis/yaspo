using Domain.Enums;

namespace Domain.Interfaces;

public interface IPlanEnforcementService
{
    Task CheckStaffLimitAsync(string tenantId);
    Task CheckStudentLimitAsync(string tenantId, int countToAdd = 1);
    Task CheckAIQuizFeatureAsync(string tenantId);
}
